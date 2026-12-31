@AGENTS.md

Everything below is the authoring guide: it applies only when a maintainer asks you to change the course itself, not when you help a learner.

# learn_terraform: authoring guide

An interactive, rustlings-style CLI course for Terraform (`terraform-learn`). It runs on **Mac** (zsh) and on **Windows through WSL** (Ubuntu, bash). Learners know the terminal, git and Docker. They have never used Terraform or AWS. Do not teach `cd`, `git commit` or `docker run` again.

Read `SPEC.md` before you write anything. It holds the goal, outline, task text, solution, checks and hints of every item, the pinned versions and the verifier. If you change a scaffold, a solution or a check, change `SPEC.md` too.

The course runs on the shared engine ([learn_engine](https://github.com/marks-mentorships/learn_engine)) with `playground=True`. Only `verifier/terraform.py` and `cli/main.py` belong to this course. The clone lives at `~/learn_terraform`.

## Files for one item

| What | Path |
|---|---|
| Lesson page | `lessons/stageN/<id>.md` (one per `type: lesson` item) |
| Exercise folder | `seed/<id>/`: the task at the top of the edited file, the scaffold, `providers.tf`, `.terraform.lock.hcl`, and an optional `setup.sh` |
| Reference solution | `tests/solutions/<id>.sh` |
| Hints | `hints/stageN/<id>.md`: exactly 3 `## Hint N` sections. Hint 3 shows the decisive lines. |
| Check rules | `terraform_checks.rules` on the item in `curriculum.yaml` |
| Verifier-only files | `verifier/fixtures/<id>/` |
| Quiz | `quiz/stageN.yaml`, attached to the stage's last item |
| Drawings | `drawings/src/stageN/<id>/NN_name.js`, rendered to `images/stageN/<id>/NN_name.png` |

An exercise has no page of its own. Its `lesson:` points at the lesson page that teaches it, so one lesson page serves one to four exercises. Its `exercise:` is the file the learner edits, in `playground/<id>/`.

Lessons are written in Markdown and built to HTML. See "Building lessons and drawings". The course's words are defined in `GLOSSARY.md`; use them.

## Item format

```yaml
      - id: first_file
        title: "Your first resource"
        type: exercise
        lesson:   lessons/stage1/plan_and_apply.html
        exercise: playground/first_file/main.tf
        hints:    hints/stage1/first_file.md
        verifier: terraform
        terraform_checks:
          rules:
            - {type: "state_resource", name: "local_file.readme", address: "local_file.readme", values: {"filename": "lake/README.md"}}
            - {type: "clean_plan", name: "nothing left to change"}
```

There is no `original:`. The `x` key builds the whole folder again from `seed/<id>/`.

## Writing style

- Short, plain sentences. Active voice. One idea per sentence. Bold a term the first time you define it.
- Show the code or the command, then its real output, then say what each part does.
- No filler words, no hype, no em dashes.
- People: **Linh** (founder), **Tuan**, **An**, **Hoa**, **Bao** (colleagues). The learner is "you". The company is the homestay booking company in Hanoi.
- Say **state**, **plan**, **resource**, **provider**, **module**, **drift** as Terraform does. Say "the folder" for a root module until Stage 5.
- Do not use a feature before the item that teaches it. The order is: resources, references, state, moved and removed, variables, for_each, Docker, modules, S3, IAM, backend, import and drift, saved plans and tests.
- Say what is different on real AWS whenever LocalStack hides it: enforced IAM, cost, and data that stays.
- Where Mac and WSL differ, write both, as `**Mac:** ...` and `**WSL:** ...` lines.

**Lesson page:** `# Title`, short `##` sections in the order of the outline, at least the one drawing from `SPEC.md` next to the text it explains, the worked example with its output, `## Common mistakes`, and a last line: `Press \`n\` to move on.` The worked example is never the solution of an exercise.

**The task comment:** `# Exercise: ...`, one or two lines of reason, then numbered steps. Name every resource, file and value that the check looks for. Put the commands in the steps. Mark what must not be changed.

**Hints:** Hint 1 says where to look. Hint 2 names the tool. Hint 3 shows the decisive lines.

## Show real output

Never type Terraform output by hand. Run it and paste it, with `-no-color`:

```bash
source env.sh
terraform plan -no-color
```

You may cut long parts. Mark the cut with `...` on a line of its own. If you write a claim about behaviour, run it first. `SPEC.md` has a list, "Facts that are easy to get wrong".

## Course-wide conventions

- Every provider version is exact, and the same in every folder. To move one, change it in every `providers.tf`, in `seed/download_providers/main.tf`, in `seed/start_localstack/main.tf` and in `curriculum.yaml`, and make new lock files:

```bash
terraform providers lock -platform=darwin_arm64 -platform=darwin_amd64 -platform=linux_amd64 -platform=linux_arm64
```

- There are three kinds of folder: local (with random), docker, and aws. Copy `providers.tf` and `.terraform.lock.hcl` from an exercise of the same kind.
- LocalStack stays on `4.14.0`. Newer images need an account. Never write `latest`.
- Every AWS provider block has fixed keys `test`, endpoints on `localhost:4566` and the three skip lines. Without them, a learner's real AWS profile could be used. Never leave them out, not even in a lesson's example.
- Paths in the code are relative to the exercise folder: `lake/...`, `out/...`, `docs/...`.
- Container names start with `tf-`. Each exercise has its own names, buckets and roles, so that a forgotten destroy does not break the next one. Host ports are 8088, 5544 and 4566, always on 127.0.0.1.
- Buckets are named `homestay-...`. The tag for the team is `team = "data"`.
- `docker_image` always has `keep_locally = true`.

## Seeds and setup.sh

The engine copies `seed/<id>/` to `playground/<id>/`, runs `bash setup.sh` there, and deletes `setup.sh`.

- `setup.sh` removes what an earlier try left outside the folder: containers, volumes, buckets, roles. A fresh folder has lost its state, so Terraform cannot do that itself.
- It must succeed when Docker or LocalStack is not running: end each command with `|| true` and send its output to /dev/null.
- It must finish in 60 seconds. It must only name this exercise's own things. Never use `docker prune`.
- It runs with an empty home folder. The engine passes `DOCKER_HOST` through `seed_env`.
- It must run on Mac (bash 3.2) and on WSL. No `sed -i`, no bash 4 features.
- A seed may hold a `terraform.tfstate`. Make it with a real `terraform apply`, never by hand. If you make it again, its random names change: update `curriculum.yaml` and `SPEC.md`.
- Never put secrets or real account ids in a seed. The state in a seed is only allowed because everything in it is made up.

## Check rules

The rule types are in `SPEC.md`, "Verifier design".

- Every rule has a `name` that says in plain words what is true when it passes.
- Check the end state, not the commands: the state, a plan, and the real container or bucket.
- Most exercises end with `clean_plan`. It proves that code, state and reality agree.
- Use `plan_with` to prove that code is general: plan with another value and look at the result.
- Use `config_refers` only when the task asks for a reference, because a typed-in value gives the same state.
- Never match Terraform's human output, except the title of an error in `plan_with`.
- Every exercise must fail on the fresh folder, and also after `init` and `apply` of the untouched scaffold.
- Try the usual wrong solutions. If one passes, change the task or add a rule.
- Give a rule a `message` when the learner can only fix it by going back to an earlier step.

## Tests

```bash
uv run pytest tests/test_course_files.py                   # files only, 1 second
uv run pytest tests/test_solutions.py -k "first_file"      # one exercise
uv run pytest tests/test_solutions.py -m "not docker"      # everything that needs only Terraform
uv run pytest                                              # everything; also starts LocalStack
uv run terraform-learn lint
```

`tests/test_solutions.py` works in a temporary copy of the course, but containers, buckets and ports have the same names as in your playground. A run removes the containers and buckets of the exercises it tests.

`lint` wants the `playground/` folders to exist. In a fresh clone, `uv run terraform-learn reset --yes` makes them. That command also deletes everybody's work in `playground/`, removes the course's containers and stops LocalStack. Never run it while others work in the same clone. `reset` and `lint` are also what CI runs.

A solution script runs with `playground/<id>/` as its folder and with `TF_PLUGIN_CACHE_DIR` set. It uses `-auto-approve` and must exit with 0. It may reach the end in any way.

## Quizzes

One file per stage, 8 to 12 questions, on the topics at the end of each stage in `SPEC.md`. Format as in `learn_git_github/quiz/stage3.yaml`: `multiple_choice` with options `a` to `d` or True/False, an `explanation`, and a `related_item` that names an item id from this stage.

- The correct option must not be the longest one.
- Spread the correct answers across a, b, c and d.
- The engine shuffles the options. Do not write "all of the above" or "the first option".
- Prefer "what will this plan do?" with a few lines of real plan output to "what is the definition of?".

## Building lessons and drawings

Run everything from the course root. If your shell has another virtual environment active, put `env -u VIRTUAL_ENV` in front of `uv run`.

**One lesson page.** Write `lessons/stageN/<id>.md`, where `<id>` is the item id in `curriculum.yaml`. Then build it:

```bash
uv run python build_lessons.py lessons/stageN/<id>.md    # writes <id>.html next to it
```

Commit both files. The course opens the `.html`. Never edit it by hand, and build again after each change: a test compares the two. Always pass a path. Without one, the script rebuilds every page, also those of other agents. The first line of the Markdown is the page title. Hints and quizzes are not built.

**One drawing.** Write `drawings/src/stageN/<id>/NN_name.js` (`01_`, `02_`, ...). It starts with these comment lines:

```js
// size: 2000x1200
// out: images/stageN/<id>/NN_name.png
// Reader gets: one sentence, what the reader should understand at a glance
```

The first two lines are required. `out:` is relative to the course root. Then render it with Node 22 (the default `node` on this Mac is 18):

```bash
cd drawings
export PATH="$HOME/.nvm/versions/node/v22.23.2/bin:$PATH"
npm ci                                               # only when node_modules/ is missing; never while others render
npx playwright install chromium-headless-shell       # once per computer
node render.mjs src/stageN/<id>/NN_name.js           # always name the file; no argument renders all
```

Commit the `.js` and the `.png`. Link it in the lesson as `![what the picture shows](../../images/stageN/<id>/NN_name.png)`. The alt text says what the picture shows, not "diagram".

`drawings/src/stage0/what_is_iac/01_by_hand_or_as_code.js` is a working example. These helpers are ready to use:

| Helper | Draws |
|---|---|
| `text(s, x, y, size, anchor, color)` | one line of text; `anchor` is `'middle'` (default), `'start'` or `'end'` |
| `lines([...], x, y, size, lineHeight, anchor, color)` | several lines, such as code or plan output |
| `rect(x, y, w, h)`, `ell(cx, cy, w, h)`, `line(x1, y1, x2, y2)`, `curve([[x, y], ...])`, `arrow([[x, y], ...])` | shapes; the last argument may be `{stroke: BLUE, strokeWidth: 3}` |
| `frame(x, y, w, h, 'editor', 'main.tf')` | a window; also `'terminal'` or `'browser'`. Returns the y where the content starts |
| `cyl(x, y, w, h)` | a storage cylinder: a bucket, a volume or a database |
| `highlight(x, y, w, h)` | the violet swipe. Call it before you draw the ink on top |
| `person(x, groundY, {s, pose, to, look, mood})` | a person; `pose` is `'rest'`, `'wave'`, `'think'` or `'point'` with `to: [x, y]` |
| `signature()` | the last line of every drawing, bottom right |

Colours are `INK`, `GREY`, `BLUE` and `VIOLET`.

**Style.**

- Ink on white, hand-drawn. 2000 wide, 900 to 1200 high.
- The page shows a picture about 810 px wide. Keep text at 34 or larger, and code at 36 or larger.
- At most one violet highlight, on the point. At most one blue accent (one arrow, or one set of arrows with the same meaning). Everything else is black or grey.
- Draw real data, not icons: real addresses, file names, values, plan symbols and output from this course.
- No logos. Write the name of the tool in a box.
- Open every PNG after every render. Check for cut-off text, overlaps, arrows that miss, and wrong data. A fix often moves something else.

## Rules for agents working in parallel

- Touch only your own stage's files: `lessons/stageN/`, `hints/stageN/`, `quiz/stageN.yaml`, and its drawings and images.
- Do not edit `curriculum.yaml`, `seed/`, `verifier/`, `setup/`, `env.sh`, `data/` or the tests. If something there is wrong, say so in your report.
- Stages 6 to 9 share one LocalStack container and fixed names. Two agents must not run the same exercise at the same time on one computer. Never stop `tf-localstack` while others work.
- Do not run `terraform-learn reset`, the whole test suite, or `render.mjs` and `build_lessons.py` without a path while others work.
- Copy `providers.tf` and `.terraform.lock.hcl` from a seed of the same kind into every scratch folder. With the lock file, `terraform init` only reads the shared provider cache. Without it, init downloads again and overwrites the cache while others use it. For a folder without a lock file, such as `download_providers`, first set `TF_PLUGIN_CACHE_DIR` to an existing scratch folder of your own.
- To try an exercise, use its own `playground/<id>/`. For a lesson's worked example, use a scratch folder outside the repo, with other container and bucket names than the exercises have. Remove what you made.
- Never run a course file against a real AWS account.
- Do not commit or push unless your task says so.
- Do not link to private repos of the organisation (the dbt, Airflow and Spark courses).
