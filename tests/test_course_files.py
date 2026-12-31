"""Checks of the course files that need neither Terraform nor Docker."""

import re
import subprocess
import sys
from pathlib import Path

import pytest
import yaml
from learn_engine import Course

from build_lessons import render
from verifier.terraform import RULES

from test_tutor_skill import test_the_two_copies_are_identical  # noqa: F401  CI runs only this file

ROOT = Path(__file__).resolve().parent.parent
ITEMS = [item for stage in yaml.safe_load((ROOT / "curriculum.yaml").read_text())["stages"] for item in stage["items"]]
EXERCISES = [item for item in ITEMS if item["type"] == "exercise"]
PAGES = sorted((ROOT / "lessons").rglob("*.md"))
PINS = {"hashicorp/local": "2.9.1", "hashicorp/random": "3.9.1", "kreuzwerker/docker": "4.7.0", "hashicorp/aws": "6.75.0"}


def test_the_engine_reads_every_item():
    assert [i.id for i in Course(ROOT, name="terraform-learn").items] == [i["id"] for i in ITEMS]


@pytest.mark.parametrize("item", EXERCISES, ids=[i["id"] for i in EXERCISES])
def test_exercise_files(item):
    playground, folder, file = item["exercise"].split("/", 2)
    assert (playground, folder) == ("playground", item["id"])
    assert (ROOT / "seed" / folder / file).is_file()
    assert (ROOT / "tests" / "solutions" / f"{folder}.sh").is_file()
    for rule in item["terraform_checks"]["rules"]:
        assert rule["type"] in RULES and rule["name"]
    hints = ROOT / item["hints"]
    if hints.is_file():  # lint reports the missing ones
        assert re.findall(r"^## (.*)$", hints.read_text(), re.M) == ["Hint 1", "Hint 2", "Hint 3"]


def test_every_folder_uses_the_pinned_providers():
    for lock in (ROOT / "seed").glob("*/.terraform.lock.hcl"):
        found = dict(re.findall(r'provider "registry\.terraform\.io/(\S+)" \{\s+version\s+= "(\S+)"', lock.read_text()))
        assert found and found.items() <= PINS.items(), f"{lock}: {found}"


def test_the_data_files_come_from_the_generator(tmp_path):
    (tmp_path / "make_data.py").write_text((ROOT / "data" / "make_data.py").read_text())
    subprocess.run([sys.executable, str(tmp_path / "make_data.py")], cwd=tmp_path, check=True)
    for month in ("2020-01", "2020-02", "2020-03"):
        name = f"bookings_{month}.csv"
        made = next(tmp_path.rglob(name)).read_bytes()
        assert made == (ROOT / "data" / name).read_bytes()
        assert made == (ROOT / "seed/final_lake/data" / name).read_bytes() == (ROOT / "seed/upload_the_data/data" / name).read_bytes()


@pytest.mark.parametrize("page", PAGES, ids=[p.stem for p in PAGES])
def test_lesson_page(page):
    html = page.with_suffix(".html")
    assert html.is_file() and html.read_text() == render(page), "build it again: uv run python build_lessons.py"
    images = re.findall(r"!\[([^\]]*)\]\(([^)]+)\)", page.read_text())
    assert images, "a lesson needs a drawing"
    for alt, source in images:
        assert alt.strip(), f"{source} has no alt text"
        assert (page.parent / source).is_file(), f"{source} does not exist"
