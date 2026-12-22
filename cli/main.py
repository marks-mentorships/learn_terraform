"""terraform-learn: infrastructure as code for data teams."""

import subprocess
from pathlib import Path

from learn_engine import Course, Hooks, run, run_command
from verifier.terraform import TerraformVerifier, docker_host

ROOT = Path(__file__).resolve().parent.parent
CONTAINERS = ["tf-docs", "tf-warehouse", "tf-net-loader", "tf-net-warehouse", "tf-prod-warehouse"]
VOLUMES = ["tf-warehouse-data", "tf-prod-data"]


def remove_containers(course: Course, yes: bool) -> None:
    for command in (["docker", "rm", "-f", "-v", *CONTAINERS], ["docker", "volume", "rm", *VOLUMES],
                    ["docker", "network", "rm", "tf-net"]):
        subprocess.run(command, capture_output=True)  # not there is fine
    run_command(["docker", "compose", "-f", "setup/compose.yaml", "down"], cwd=course.root)


app = run(
    ROOT,
    name="terraform-learn",
    verifiers={"terraform": TerraformVerifier},
    hooks=Hooks(reset_steps=[remove_containers]),
    reset_warning="It also removes the course's containers, volumes and LocalStack.",
    playground=True,
    seed_env=docker_host(),
)

if __name__ == "__main__":
    app()
