"""Do every exercise with the real CLI: the untouched scaffold fails, the solution passes.

Runs in a temporary copy of the course, so your own playground/ is not touched. Containers, buckets
and ports have fixed names, though: do not run it in parallel with itself or with someone's exercise.
One exercise: pytest tests/test_solutions.py -k first_file. Without Docker: pytest -m "not docker".
"""

import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

import pytest
from learn_engine import Course
from learn_engine.exercises import seed_exercise

from verifier.terraform import docker_host

ROOT = Path(__file__).resolve().parent.parent
SOLUTIONS = ROOT / "tests" / "solutions"
EXERCISES = [i.id for i in Course(ROOT, name="terraform-learn").items if i.type == "exercise"]
ENV = {k: v for k, v in os.environ.items() if not k.startswith(("TF_", "AWS_")) and k not in ("STATE_DIR", "COURSE_ROOT")}
ENV |= {"CHECKPOINT_DISABLE": "1", "TF_INPUT": "0", "TF_PLUGIN_CACHE_DIR": str(ROOT / ".providers"), **docker_host()}

APPLY = "terraform apply -auto-approve\n"
TRUST_JSON = '''jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = ["sts:AssumeRole"]
      Principal = { Service = ["glue.amazonaws.com"] }
    }]
  })'''
TRUST_DOCUMENT = "data.aws_iam_policy_document.trust.json"
MOVED = "moved {\n  from = random_pet.bucket\n  to   = random_pet.lake_name\n}\n"
REMOVED = "removed {\n  from = local_file.campaigns\n  lifecycle {\n    destroy = false\n  }\n}\n"
ETAG = '  etag   = filemd5("data/${each.value}")\n'
GOLD = '"${local.bucket_arn}/gold/*"'
TAG = '''    team        = "data"\\n    cost_center = "FIN-42"\\n'''
SHA = '"f9c0cd7435e12e700a7466fe68da1db8c851568b522cace9823bc7131aef17bb"'

# Other answers: (exercise, what is different, must it pass, {old: new} in the solution script, text to add at its end)
VARIANTS = [
    ("change_a_file", "version 2 first", False, {"init\n" + APPLY: "init\n"}, ""),
    ("change_a_file", "one more apply", True, {}, APPLY),
    ("reference_resources", "typed-in checksum", False, {"local_file.bookings.content_sha256": SHA}, ""),
    ("destroy_it", "files deleted by hand", False, {"terraform destroy -auto-approve": "rm -r scratch"}, ""),
    ("destroy_it", "a second destroy", True, {}, "terraform destroy -auto-approve\n"),
    ("rename_with_moved", "no moved block", False, {MOVED: ""}, ""),
    ("forget_with_removed", "no removed block", False, {REMOVED: ""}, ""),
    ("validate_a_variable", "range ends at 364", False, {"<= 365": "<= 364"}, ""),
    ("one_per_layer", "count", False, {"set(string)": "list(string)", "for_each = var.layers": "count = length(var.layers)",
                                       "${each.key}": "${var.layers[count.index]}"}, ""),
    ("warehouse_volume", "container not replaced", False, {APPLY.strip() + " -replace=docker_container.warehouse": ""}, ""),
    ("warehouse_volume", "one more apply", True, {}, APPLY),
    ("protect_the_data", "ignore_changes = all", False, {"ignore_changes = [labels]": "ignore_changes = all"}, ""),
    ("upload_the_data", "no etag", False, {ETAG: ""}, ""),
    ("upload_the_data", "every file, notes too", False, {'"*.csv"': '"*"'}, ""),
    ("upload_the_data", "each.key", True, {"each.value": "each.key"}, ""),
    ("read_only_policy", "all layers readable", False, {GOLD: '"${local.bucket_arn}/*"'}, ""),
    ("read_only_policy", "GetObject on the bucket", False, {GOLD: "local.bucket_arn"}, ""),
    ("read_only_policy", "silver readable too", False,
     {GOLD: GOLD + ', "${local.bucket_arn}/silver/*"'}, ""),
    ("tighten_a_policy", "silver readable too", False,
     {'["${local.bucket_arn}/bronze/*"]': '["${local.bucket_arn}/bronze/*", "${local.bucket_arn}/silver/*"]'}, ""),
    ("role_for_the_pipeline", "trust policy as jsonencode", True, {TRUST_DOCUMENT: TRUST_JSON}, ""),
    ("final_lake", "trust policy as jsonencode", True, {TRUST_DOCUMENT: TRUST_JSON}, ""),
    ("move_state_to_s3", "no use_lockfile", False, {"    use_lockfile = true\n": ""}, ""),
    ("undo_the_drift", "not applied again", False, {"answers.txt\n" + APPLY: "answers.txt\n"}, ""),
    ("keep_the_change", "old code applied", False, {TAG: '    team = "data"\\n', "-refresh-only ": ""}, ""),
    ("saved_plan", "not applied", False, {"terraform apply release.tfplan": ""}, ""),
    ("write_a_test", "weak assert", False,
     {'output.bucket_name == "homestay-lake-dev"': 'startswith(output.bucket_name, "homestay")'}, ""),
]


def needs_docker(item_id: str) -> bool:
    lock = ROOT / "seed" / item_id / ".terraform.lock.hcl"
    return lock.is_file() and any(name in lock.read_text() for name in ("kreuzwerker/docker", "hashicorp/aws"))


def case(item_id: str, *rest, name: str = ""):
    marks = [pytest.mark.docker] if needs_docker(item_id) else []
    return pytest.param(item_id, *rest, id=f"{item_id}-{name}" if name else item_id, marks=marks)


@pytest.fixture(scope="session")
def localstack():
    if subprocess.run(["docker", "info"], capture_output=True).returncode != 0:
        pytest.skip("Docker is not running")
    # Left running afterwards: other people's exercises may use it.
    subprocess.run(["docker", "compose", "-f", "setup/compose.yaml", "up", "-d"], cwd=ROOT, check=True)
    for _ in range(60):
        if subprocess.run(["docker", "exec", "tf-localstack", "awslocal", "s3", "ls"], capture_output=True).returncode == 0:
            return
        time.sleep(2)
    pytest.fail("LocalStack does not answer")


@pytest.fixture(scope="session")
def course(tmp_path_factory) -> Course:
    root = tmp_path_factory.mktemp("course")
    for name in ("cli", "verifier", "seed", "setup"):
        shutil.copytree(ROOT / name, root / name, ignore=shutil.ignore_patterns("__pycache__"))
    shutil.copy(ROOT / "curriculum.yaml", root)
    (ROOT / ".providers").mkdir(exist_ok=True)
    (root / ".providers").symlink_to(ROOT / ".providers")
    return Course(root, name="terraform-learn", playground=True, seed_env=docker_host())


@pytest.fixture
def fresh(course, request):
    # What `x` does: a new folder, and the containers and buckets of the last try are gone.
    if request.node.get_closest_marker("docker"):
        request.getfixturevalue("localstack")
    item = course.get_item(request.getfixturevalue("item_id"))

    def build() -> Path:
        assert seed_exercise(course, item), f"seed/{item.id} is missing"
        return course.root / "playground" / item.id

    yield build
    build()


def sh(script: str, folder: Path) -> subprocess.CompletedProcess:
    return subprocess.run(["bash", "-e"], input=script, cwd=folder, env=ENV, capture_output=True, text=True, timeout=600)


def verify(course: Course, item_id: str) -> tuple[bool, str]:
    (course.root / "progress.txt").write_text(f"{item_id}\n")
    env = {**ENV, "PYTHONPATH": str(course.root), "PYTHONDONTWRITEBYTECODE": "1", "COLUMNS": "200"}
    run = subprocess.run([sys.executable, "-m", "cli.main", "verify"], cwd=course.root, env=env,
                         capture_output=True, text=True, timeout=600)
    assert run.returncode == 0, run.stdout + run.stderr
    passed = "Exercise passed" in run.stdout
    assert passed != ("FAIL" in run.stdout), run.stdout
    return passed, run.stdout


@pytest.mark.parametrize("item_id", [case(i) for i in EXERCISES])
def test_exercise(item_id, course, fresh):
    folder = fresh()
    passed, screen = verify(course, item_id)
    assert not passed, f"passes on the fresh folder\n{screen}"

    # Some scaffolds cannot be applied; that is part of their task.
    sh("terraform init && terraform apply -auto-approve", folder)
    passed, screen = verify(course, item_id)
    assert not passed, f"passes when the untouched scaffold is applied\n{screen}"

    folder = fresh()
    run = sh((SOLUTIONS / f"{item_id}.sh").read_text(), folder)
    assert run.returncode == 0, f"the solution stops\n{run.stdout[-3000:]}\n{run.stderr}"
    passed, screen = verify(course, item_id)
    assert passed, f"the solution does not pass\n{screen}"


@pytest.mark.parametrize("item_id, must_pass, edits, more", [case(i, ok, edits, more, name=name) for i, name, ok, edits, more in VARIANTS])
def test_other_answer(item_id, must_pass, edits, more, course, fresh):
    script = (SOLUTIONS / f"{item_id}.sh").read_text()
    for old, new in edits.items():
        assert old in script, f"the solution no longer holds {old!r}"
        script = script.replace(old, new)
    run = sh(script + more + "terraform fmt\n", fresh())  # so that nothing fails for its spaces alone
    assert run.returncode == 0, f"the script stops\n{run.stdout[-3000:]}\n{run.stderr}"
    passed, screen = verify(course, item_id)
    print(screen)  # pytest -rP shows why a wrong answer fails
    assert passed == must_pass, screen
