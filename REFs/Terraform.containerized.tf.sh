#!/usr/bin/env bash
# Run Terraform in a container, with short-lived credentials for gd9-org-sbx-01.
#   bash tf.sh init | plan | apply | destroy | ...
set -euo pipefail

TF_IMAGE="${TF_IMAGE:-hashicorp/terraform:1.17.3}"
AWS_PROFILE="${AWS_PROFILE:-sbx-dev}"       # SSO profile for gd9-org-sbx-01
EXPECTED_ACCOUNT="472158500598"             # gd9-org-sbx-01

cd "$(dirname "$0")"

# Fail fast if the profile points anywhere else (provider enforces this too).
account=$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text) || {
  echo "No valid session: run 'aws sso login --profile $AWS_PROFILE'" >&2; exit 1; }
if [[ "$account" != "$EXPECTED_ACCOUNT" ]]; then
  echo "Profile $AWS_PROFILE is account $account, expected $EXPECTED_ACCOUNT (gd9-org-sbx-01)" >&2
  exit 1
fi

# Export temporary credentials from the SSO profile; nothing is written to disk.
eval "$(aws configure export-credentials --profile "$AWS_PROFILE" --format env)"

tty_flag=(); [[ -t 0 && -t 1 ]] && tty_flag=(-it)

# Share the host's ~/.terraformrc and provider cache with the container, so
# .terraform/providers holds symlinks into the cache instead of a ~777M copy.
# The cache is mounted at the same absolute path as on the host, so those
# symlinks also resolve on the host.
TF_RC="$HOME/.terraformrc"
PLUGIN_CACHE="$HOME/.terraform.d/plugin-cache"
mkdir -p "$PLUGIN_CACHE"
rc_mount=(); [[ -f "$TF_RC" ]] && rc_mount=(-v "$TF_RC:/tmp/.terraformrc:ro")

exec docker run --rm "${tty_flag[@]}" \
    -u "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY -e AWS_SESSION_TOKEN \
    -e TF_IN_AUTOMATION=1 \
    -e TF_PLUGIN_CACHE_DIR="$PLUGIN_CACHE" \
    "${rc_mount[@]}" \
    -v "$PLUGIN_CACHE:$PLUGIN_CACHE" \
    -v "$PWD:/workspace" -w /workspace \
    "$TF_IMAGE" "$@"
