# Run this once in every new terminal tab, from any folder:  source ~/learn_terraform/env.sh
_course="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"

# One shared copy of each provider. Without it, every AWS exercise would unpack 735 MB again.
export TF_PLUGIN_CACHE_DIR="$_course/.providers"
mkdir -p "$TF_PLUGIN_CACHE_DIR"

# No "a new version is available" lines.
export CHECKPOINT_DISABLE=1

# Terraform's docker provider does not follow `docker context`. Tell it where Docker listens.
if [ -z "${DOCKER_HOST:-}" ] && command -v docker >/dev/null 2>&1; then
  DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}' 2>/dev/null)"
  if [ -n "$DOCKER_HOST" ]; then export DOCKER_HOST; else unset DOCKER_HOST; fi
fi
unset _course
echo "Ready. Providers are cached in $TF_PLUGIN_CACHE_DIR"
