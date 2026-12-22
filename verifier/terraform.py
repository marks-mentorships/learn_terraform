"""TerraformVerifier: check a learner's Terraform folder, its state, and what it really built.

Reads `terraform_checks.rules` of the matching curriculum.yaml item. One rule gives one
TestResult. Terraform runs in playground/<id>/. The verifier never runs init, apply or destroy
there, and never takes the state lock.
"""

import fnmatch
import json
import os
import re
import shlex
import shutil
import subprocess
import tempfile
import urllib.request
from pathlib import Path

from learn_engine import BaseVerifier, TestResult, VerifyResult, find_item_spec

ROOT = Path(os.environ.get("COURSE_ROOT", Path(__file__).resolve().parent.parent))
FIXTURES = ROOT / "verifier" / "fixtures"
LOCALSTACK = "tf-localstack"
TIMEOUT = 120  # seconds; the first AWS provider start is slow


class CheckError(Exception):
    """A check did not pass. The message goes to the learner."""


def docker_host() -> dict:
    """{"DOCKER_HOST": ...} for the learner's Docker context: the docker provider does not follow contexts."""
    host = os.environ.get("DOCKER_HOST", "")
    if not host and shutil.which("docker"):
        host = subprocess.run(["docker", "context", "inspect", "--format", "{{.Endpoints.docker.Host}}"],
                              capture_output=True, text=True).stdout.strip()
    return {"DOCKER_HOST": host} if host else {}


def _clean_env() -> dict:
    """The learner's environment without anything that changes what Terraform or AWS would do."""
    env = {k: v for k, v in os.environ.items() if not k.startswith(("TF_", "AWS_"))}
    return {**env, "CHECKPOINT_DISABLE": "1", "TF_IN_AUTOMATION": "1", **docker_host()}


def _dig(data, path: str):
    """`a.b.0.c` into nested dicts and lists. A missing step gives None."""
    for key in path.split("."):
        if key == "0" and isinstance(data, dict):
            continue  # IAM accepts one statement without a list around it
        try:
            data = data[int(key)] if isinstance(data, list) else data[key]
        except (KeyError, IndexError, TypeError, ValueError):
            return None
    return data


def _matches(got, want) -> bool:
    """`want` is a plain value, {json: value} (got is a JSON text) or {contains: [...]} (got is a list)."""
    if isinstance(want, dict) and set(want) == {"json"}:
        try:
            return json.loads(got) == want["json"]
        except (TypeError, ValueError):
            return False
    if isinstance(want, dict) and set(want) == {"contains"}:
        return isinstance(got, list) and all(x in got for x in want["contains"])
    if isinstance(got, list) and len(got) == 1 and not isinstance(want, list):
        got = got[0]  # IAM accepts "x" and ["x"], and gives back what the learner wrote
    return got == want


def _need(values, wanted: dict, what: str) -> None:
    for path, want in wanted.items():
        got = _dig(values, path)
        if not _matches(got, want):
            raise CheckError(f"{what}: {path} is {json.dumps(got)}")


def _walk(module: dict):
    yield from module.get("resources", [])
    for child in module.get("child_modules", []):
        yield from _walk(child)


def _first_error(text: str) -> str:
    text = re.sub(r"\x1b\[[0-9;]*m", "", text)
    lines = [re.sub(r"^[\s╷│╵]+", "", ln).strip() for ln in text.splitlines()]
    for i, line in enumerate(lines):
        if line.startswith("Error:"):
            where = next((ln for ln in lines[i:] if ln.startswith("on ")), "")
            return f"{line} {where}".strip()
    return " ".join(ln for ln in lines if ln)[:200] or "terraform failed without a message"


def _changed(plan: dict) -> list[str]:
    return [c["address"] for c in plan.get("resource_changes", []) if c["change"]["actions"] not in (["no-op"], ["read"])]


class Workspace:
    """One learner folder. Keeps the state and the plain plan for the length of one verify call."""

    def __init__(self, item_id: str):
        self.item_id = item_id
        self.dir = ROOT / "playground" / item_id
        self.env = _clean_env()
        self._state = self._plan = None

    def tf(self, *args: str, cwd: Path | None = None) -> subprocess.CompletedProcess:
        try:
            return subprocess.run(["terraform", *args], cwd=cwd or self.dir, env=self.env, text=True,
                                  capture_output=True, stdin=subprocess.DEVNULL, timeout=TIMEOUT)
        except FileNotFoundError:
            raise CheckError('terraform is not on your PATH. See the lesson "Install the tools".')
        except subprocess.TimeoutExpired:
            raise CheckError(f"`terraform {args[0]}` took longer than {TIMEOUT} seconds. Is Docker or LocalStack running?")

    def need_init(self) -> None:
        if not (self.dir / ".terraform").is_dir():
            raise CheckError(f"Run `terraform init` in {self.dir.relative_to(ROOT)} first.")

    def tf_json(self, *args: str) -> dict:
        self.need_init()
        run = self.tf(*args)
        if run.returncode != 0:
            raise CheckError(_first_error(run.stderr))
        return json.loads(run.stdout)

    def state(self) -> dict:
        if self._state is None:
            self._state = self.tf_json("show", "-json").get("values") or {}
        return self._state

    def resources(self) -> dict:
        return {r["address"]: r["values"] for r in _walk(self.state().get("root_module", {})) if r["mode"] == "managed"}

    def run_plan(self, variables: dict, destroy: bool = False) -> tuple[dict | None, str]:
        """(the plan as JSON, "") or (None, the error text)."""
        self.need_init()
        args = [f"-var={k}={v if isinstance(v, str) else json.dumps(v)}" for k, v in variables.items()]
        with tempfile.TemporaryDirectory() as tmp:
            out = str(Path(tmp) / "check.tfplan")
            run = self.tf("plan", "-input=false", "-lock=false", "-no-color", f"-out={out}",
                          *(["-destroy"] if destroy else []), *args)
            return (self.tf_json("show", "-json", out), "") if run.returncode == 0 else (None, run.stderr)

    def plan(self) -> dict:
        if self._plan is None:
            self._plan = self.run_plan({})
        plan, error = self._plan
        if plan is None:
            raise CheckError("`terraform plan` fails: " + _first_error(error))
        return plan

    def state_file(self, name: str) -> dict:
        path = self.dir / name
        if not path.is_file() or not path.stat().st_size:
            raise CheckError(f"There is no {name} yet. Follow the steps in order.")
        return json.loads(path.read_text())


# --- Rules: (rule, workspace). Return when the check passes, raise CheckError when it does not. ---

def providers(rule, ws):
    found = ws.tf_json("version", "-json").get("provider_selections", {})
    for name, version in rule["versions"].items():
        got = found.get(f"registry.terraform.io/{name}")
        if got != version:
            raise CheckError(f"provider {name} is {got or 'missing'}, expected {version}. Fix main.tf, then run `terraform init`.")


def fmt(rule, ws):
    run = ws.tf("fmt", "-check", "-recursive", "-no-color")
    if run.returncode != 0:
        raise CheckError(_first_error(run.stderr) if run.stderr else f"Run `terraform fmt`. Not formatted: {', '.join(run.stdout.split())}")


def validate(rule, ws):
    ws.need_init()
    run = ws.tf("validate", "-no-color")
    if run.returncode != 0:
        raise CheckError(_first_error(run.stderr))


def state_resource(rule, ws):
    found = ws.resources().get(rule["address"])
    if rule.get("absent"):
        if found:
            raise CheckError(f"{rule['address']} is still in the state")
        return
    if not found:
        raise CheckError(f"{rule['address']} is not in the state. Did you run `terraform apply`?")
    _need(found, rule.get("values", {}), rule["address"])


def state_addresses(rule, ws):
    got, want = set(ws.resources()), set(rule["addresses"])
    if got != want:
        raise CheckError(f"missing from the state: {sorted(want - got) or 'nothing'}; not expected: {sorted(got - want) or 'nothing'}")


def output(rule, ws):
    name = rule["output"]
    found = ws.state().get("outputs", {}).get(name)
    if found is None:
        raise CheckError(f'output "{name}" is not in the state. Declare it, then apply.')
    if rule.get("sensitive") and not found["sensitive"]:
        raise CheckError(f'output "{name}" must have sensitive = true')
    if "value" in rule and found["value"] != rule["value"]:
        raise CheckError(f'output "{name}" is {json.dumps(found["value"])}')


def clean_plan(rule, ws):
    plan = ws.plan()
    changes = _changed(plan)
    changes += [f"output.{n}" for n, c in plan.get("output_changes", {}).items() if c["actions"] != ["no-op"]]
    if changes:
        raise CheckError(f"`terraform plan` still wants to change {', '.join(changes)}")


def plan_with(rule, ws):
    """Plan with other values for the variables: does the code still do the right thing?"""
    fixtures = str(FIXTURES / ws.item_id)
    variables = {k: v.replace("{fixtures}", fixtures) if isinstance(v, str) else v for k, v in rule.get("vars", {}).items()}
    plan, error = ws.run_plan(variables, destroy=rule.get("destroy", False))
    if "error" in rule:
        if plan is not None:
            raise CheckError("Terraform must refuse this plan, but it accepts it")
        if not re.search(rule["error"], re.sub(r"[\s╷│╵]+", " ", error)):
            raise CheckError("the plan fails for another reason: " + _first_error(error))
        return
    if plan is None:
        raise CheckError("`terraform plan` fails: " + _first_error(error))
    if "changes" in rule and _changed(plan) != rule["changes"]:
        raise CheckError(f"this plan changes {_changed(plan) or 'nothing'}, expected {rule['changes'] or 'nothing'}")
    planned = {r["address"]: r["values"] for r in _walk(plan["planned_values"].get("root_module", {})) if r["mode"] == "managed"}
    if "only" in rule and set(planned) != set(rule["only"]):
        raise CheckError(f"the plan holds {sorted(planned)}, expected {rule['only']}")
    for address, wanted in rule.get("resources", {}).items():
        if address not in planned:
            raise CheckError(f"{address} is not in the plan")
        _need(planned[address], wanted, address)
    for name, want in rule.get("outputs", {}).items():
        got = plan["planned_values"].get("outputs", {}).get(name, {}).get("value")
        if got != want:
            raise CheckError(f'output "{name}" would be {json.dumps(got)}')


def config_refers(rule, ws):
    """The configuration uses `to` inside `argument` of `address`, not a typed-in value. A list means: one of these."""
    arguments, targets = ([x] if isinstance(x, str) else x for x in (rule["argument"], rule["to"]))
    resources = ws.plan()["configuration"]["root_module"].get("resources", [])
    block = next((r for r in resources if r["address"] == rule["address"]), None)
    if not block:
        raise CheckError(f"{rule['address']} is not in your configuration")
    # An argument is {"references": [...]}. A nested block is a list of such arguments.
    found = json.dumps([block.get("expressions", {}).get(a) for a in arguments])
    if not any(json.dumps(to) in found for to in targets):
        raise CheckError(f"{rule['address']}: {arguments[0]} must use {targets[0]}")


def no_default(rule, ws):
    """Every plan must be given this variable."""
    found = ws.plan()["configuration"]["root_module"].get("variables", {}).get(rule["variable"])
    if found is None:
        raise CheckError(f'variable "{rule["variable"]}" is not in your configuration')
    if "default" in found:
        raise CheckError(f'variable "{rule["variable"]}" must not have a default')


def previous_state(rule, ws):
    """The state before the last change (terraform.tfstate.backup) held this resource with another value."""
    address, key = rule["address"], rule["differs"]
    for r in ws.state_file("terraform.tfstate.backup")["resources"]:
        if f"{r['type']}.{r['name']}" == address and r["instances"]:
            if ws.resources().get(address, {}).get(key) == r["instances"][0]["attributes"].get(key):
                raise CheckError(f"{address} still has the same {key}")
            return
    raise CheckError(f"the state before your last apply did not hold {address}")


def destroyed(rule, ws):
    now = ws.state_file("terraform.tfstate")
    if now["resources"]:
        raise CheckError("there are still resources in the state. Run `terraform destroy`.")
    before = ws.state_file("terraform.tfstate.backup")
    had = {f"{r['type']}.{r['name']}" for r in before["resources"]}
    if missing := set(rule["had"]) - had:
        raise CheckError(f"never created: {sorted(missing)}. Apply everything first, then destroy.")
    # Terraform writes the state once for the refresh and once for each resource it destroys (seen in 1.11.4, 1.16.1, 1.17.3).
    if now["serial"] - before["serial"] <= len(rule["had"]):
        raise CheckError("Terraform did not destroy all of it: something was already gone. "
                         "Run `terraform apply`, then `terraform destroy`, and delete nothing by hand.")


def file(rule, ws):
    path = ws.dir / rule["path"]
    if rule.get("absent"):
        if path.exists():
            raise CheckError(f"{rule['path']} still exists")
        return
    if rule.get("kind") == "dir":
        if not path.is_dir():
            raise CheckError(f"{path.resolve()} does not exist")
        return
    if not path.is_file():
        raise CheckError(f"{rule['path']} does not exist")
    text = path.read_text(errors="replace")
    if "text" in rule and text != rule["text"]:
        raise CheckError(f"{rule['path']} has other content")
    if "matches" in rule and not re.search(rule["matches"], text, re.M):
        raise CheckError(f"{rule['path']} does not hold what the exercise asks for")


def answer(rule, ws):
    """A `key = value` line in answers.txt. The right value is fixed, or comes from the learner's own state."""
    path = ws.dir / "answers.txt"
    if not path.is_file():
        raise CheckError("answers.txt is missing. Press x for a fresh copy.")
    lines = dict(re.findall(r"^[ \t]*(\w+)[ \t]*=[ \t]*(.*?)[ \t]*$", path.read_text(), re.M))
    got = lines.get(rule["key"], "").strip("\"'`")
    if not got:
        raise CheckError(f"fill in {rule['key']} in answers.txt")
    want = rule.get("equals")
    if "from_state" in rule:
        address, _, attribute = rule["from_state"].partition(":")
        want = _dig(ws.resources().get(address), attribute)
        if want is None:
            raise CheckError(f"{address} is not in the state. Run `terraform apply` first.")
        if got != want:
            raise CheckError(f"{rule['key']} is not right yet")
    elif got.lower() != str(want).lower():
        raise CheckError(f"{rule['key']} is not right yet")


def _run(cmd: list[str], ws, what: str) -> str:
    try:
        run = subprocess.run(cmd, env=ws.env, capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=TIMEOUT)
    except FileNotFoundError:
        raise CheckError("docker is not on your PATH")
    except subprocess.TimeoutExpired:
        raise CheckError(f"{what} took longer than {TIMEOUT} seconds")
    if run.returncode != 0:
        raise CheckError(f"{what}: {(run.stderr.strip().splitlines() or ['failed'])[0]}")
    return run.stdout


def docker_inspect(rule, ws):
    name = rule["object"]
    _need(json.loads(_run(["docker", "container", "inspect", name], ws, name))[0], rule["values"], name)


def docker_exec(rule, ws):
    out = _run(["docker", "exec", rule["container"], *shlex.split(rule["cmd"])], ws, rule["container"])
    if not re.search(rule["expect"], out, re.M):
        raise CheckError(f"{rule['container']} answered {out.strip()[-120:]!r}")


def docker_logs(rule, ws):
    try:
        run = subprocess.run(["docker", "logs", rule["container"]], env=ws.env, text=True, timeout=TIMEOUT,
                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    except (OSError, subprocess.TimeoutExpired):
        raise CheckError("docker logs does not answer. Is Docker running?")
    if run.returncode != 0 or rule["expect"] not in run.stdout or rule["lacks"] in run.stdout:
        raise CheckError(f"the log of {rule['container']} does not show it")


def http_get(rule, ws):
    try:
        with urllib.request.urlopen(rule["url"], timeout=10) as response:
            body = response.read().decode(errors="replace")
    except OSError as e:
        raise CheckError(f"{rule['url']} does not answer ({e})")
    if not re.search(rule["expect"], body):
        raise CheckError(f"{rule['url']} answers, but without the expected text")


def _aws(args: str, ws) -> dict:
    """Ask LocalStack with the awslocal command inside its own container, so nothing can reach a real account."""
    running = _run(["docker", "ps", "--filter", f"name=^{LOCALSTACK}$", "--format", "{{.Names}}"], ws, "docker ps")
    if running.strip() != LOCALSTACK:
        raise CheckError("LocalStack is not running. Start it: docker compose -f ~/learn_terraform/setup/compose.yaml up -d")
    out = _run(["docker", "exec", LOCALSTACK, "awslocal", "--output", "json", *shlex.split(args)], ws, "LocalStack")
    return json.loads(out) if out.strip() else {}


def aws(rule, ws):
    _need(_aws(rule["args"], ws), rule["values"], "LocalStack")


def s3_keys(rule, ws):
    listing = _aws(f"s3api list-objects-v2 --bucket {rule['bucket']}", ws)
    got, want = {o["Key"] for o in listing.get("Contents", [])}, set(rule["keys"])
    if missing := want - got:
        raise CheckError(f"missing in s3://{rule['bucket']}: {sorted(missing)}")
    if rule.get("exact") and got - want:
        raise CheckError(f"not expected in s3://{rule['bucket']}: {sorted(got - want)}")


def policy_allows(rule, ws):
    """Work out what a stored policy allows. LocalStack keeps policies but does not enforce them.

    shortcut: knows Effect, Action and Resource; anything else is refused, until an exercise needs conditions.
    """
    def as_list(x):
        return x if isinstance(x, list) else [x]

    arn = f"arn:aws:iam::000000000000:policy/{rule['policy']}"
    version = _aws(f"iam get-policy --policy-arn {arn}", ws)["Policy"]["DefaultVersionId"]
    document = _aws(f"iam get-policy-version --policy-arn {arn} --version-id {version}", ws)["PolicyVersion"]["Document"]
    statements = as_list(document["Statement"])
    for statement in statements:
        if extra := set(statement) - {"Sid", "Effect", "Action", "Resource"}:
            raise CheckError(f"use only actions and resources in this exercise, not {sorted(extra)}")

    def allowed(action, resource):
        return {s["Effect"] for s in statements
                if any(fnmatch.fnmatchcase(action.lower(), a.lower()) for a in as_list(s["Action"]))
                and any(fnmatch.fnmatchcase(resource, r) for r in as_list(s["Resource"]))} == {"Allow"}

    for action, resource in rule["allow"]:
        if not allowed(action, resource):
            raise CheckError(f"the policy must allow {action} on {resource}")
    for action, resource in rule["deny"]:
        if allowed(action, resource):
            raise CheckError(f"the policy must not allow {action} on {resource}")


def saved_plan(rule, ws):
    name = rule["file"]
    if not (ws.dir / name).is_file():
        raise CheckError(f"{name} does not exist. Make it with `terraform plan -out={name}`.")
    got = {c["address"]: c["change"]["actions"] for c in ws.tf_json("show", "-json", name).get("resource_changes", [])}
    if got != rule["actions"]:
        raise CheckError(f"{name} holds {got}, expected {rule['actions']}")


def tests_pass(rule, ws):
    """The learner's *.tftest.hcl passes here, and fails on every broken main.tf in verifier/fixtures/<id>/."""
    ws.need_init()

    def run(folder):
        lines = ws.tf("test", "-json", cwd=folder).stdout.splitlines()
        events = [json.loads(ln) for ln in lines if ln.startswith("{")]
        summary = next((e["test_summary"] for e in events if e.get("type") == "test_summary"), {})
        return summary, next((e["@message"] for e in events if e.get("@level") == "error"), "")

    summary, error = run(ws.dir)
    if summary.get("status") != "pass" or summary["passed"] < rule["min_runs"]:
        raise CheckError(f"`terraform test` must pass at least {rule['min_runs']} runs here. {error}".strip())
    for name, meaning in rule["broken"].items():
        with tempfile.TemporaryDirectory() as tmp:
            copy = Path(tmp) / "copy"
            shutil.copytree(ws.dir, copy, symlinks=True)
            shutil.copy(FIXTURES / ws.item_id / f"{name}.tf", copy / "main.tf")
            if run(copy)[0].get("status") == "pass":
                raise CheckError(f"your tests still pass when {meaning}")


RULES = {rule.__name__: rule for rule in (
    providers, fmt, validate, state_resource, state_addresses, output, clean_plan, plan_with, config_refers, no_default,
    previous_state, destroyed, file, answer, docker_inspect, docker_exec, docker_logs, http_get, aws, s3_keys,
    policy_allows, saved_plan, tests_pass)}


class TerraformVerifier(BaseVerifier):
    def verify(self, exercise_path: str) -> VerifyResult:
        item = find_item_spec(ROOT, exercise_path) or {}
        rules = (item.get("terraform_checks") or {}).get("rules")
        if not rules:
            return VerifyResult(exercise_path, syntax_ok=False, syntax_error="curriculum.yaml has no terraform_checks for this exercise.")
        ws = Workspace(item["id"])
        if not ws.dir.is_dir():
            return VerifyResult(exercise_path, syntax_ok=False, syntax_error=f"playground/{item['id']} is missing. Press x to create it.")
        tests = []
        for rule in rules:
            try:
                RULES[rule["type"]](rule, ws)
                tests.append(TestResult(rule["name"], True))
            except CheckError as e:
                tests.append(TestResult(rule["name"], False, f"{rule['message']} ({e})" if "message" in rule else str(e)))
        return VerifyResult(exercise_path, syntax_ok=True, tests=tests)
