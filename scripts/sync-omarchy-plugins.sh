#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

PLUGINS_DIR="${OMARCHY_PLUGINS_DIR:-$HOME/.config/omarchy/plugins}"
INVENTORY_FILE="${OMARCHY_PLUGINS_INVENTORY:-$REPO_ROOT/inventory/omarchy-plugins.json}"

usage() {
  cat <<EOF
Usage: $(basename "$0") <snapshot|install> [--plugins-dir DIR] [--inventory FILE]

Subcommands:
  snapshot   Scan Omarchy plugins directory and refresh inventory/omarchy-plugins.json
  install    Install missing plugins from inventory/omarchy-plugins.json into the plugins directory
EOF
}

if [[ $# -lt 1 ]]; then
  usage >&2
  exit 1
fi

COMMAND="$1"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --plugins-dir)
      PLUGINS_DIR="$2"
      shift 2
      ;;
    --inventory)
      INVENTORY_FILE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

case "$COMMAND" in
  snapshot)
    if [[ ! -d "$PLUGINS_DIR" ]]; then
      echo "Plugins directory not found: $PLUGINS_DIR" >&2
      exit 1
    fi
    mkdir -p "$(dirname "$INVENTORY_FILE")"
    python3 - "$PLUGINS_DIR" "$INVENTORY_FILE" <<'PY'
import json
import os
import subprocess
import sys

plugins_dir, inventory_file = sys.argv[1], sys.argv[2]
plugins = []

for name in sorted(os.listdir(plugins_dir)):
    path = os.path.join(plugins_dir, name)
    if os.path.islink(path):
        plugins.append({
            "id": name,
            "type": "symlink",
            "target": os.readlink(path),
        })
    elif os.path.isdir(os.path.join(path, ".git")):
        url = subprocess.check_output(
            ["git", "-C", path, "remote", "get-url", "origin"],
            text=True,
        ).strip()
        rev = subprocess.check_output(
            ["git", "-C", path, "rev-parse", "HEAD"],
            text=True,
        ).strip()
        plugins.append({
            "id": name,
            "type": "git",
            "repository": url,
            "revision": rev,
        })

payload = {
    "purpose": "Installed Omarchy plugin inventory. Managed via scripts/sync-omarchy-plugins.sh.",
    "plugins": plugins,
}

with open(inventory_file, "w", encoding="utf-8") as fh:
    json.dump(payload, fh, indent=2)
    fh.write("\n")

print(f"Wrote {len(plugins)} plugins to {inventory_file}")
PY
    ;;

  install)
    if [[ ! -f "$INVENTORY_FILE" ]]; then
      echo "Inventory file not found: $INVENTORY_FILE" >&2
      exit 1
    fi
    mkdir -p "$PLUGINS_DIR"
    python3 - "$PLUGINS_DIR" "$INVENTORY_FILE" <<'PY'
import json
import os
import subprocess
import sys

plugins_dir, inventory_file = sys.argv[1], sys.argv[2]

with open(inventory_file, "r", encoding="utf-8") as fh:
    data = json.load(fh)

for plugin in data.get("plugins", []):
    plugin_id = plugin["id"]
    dest = os.path.join(plugins_dir, plugin_id)
    plugin_type = plugin.get("type", "git")

    if os.path.lexists(dest):
        print(f"skip (exists): {plugin_id}")
        continue

    if plugin_type == "symlink":
        target = plugin["target"]
        if os.path.exists(target):
            os.symlink(target, dest)
            print(f"linked: {plugin_id} -> {target}")
        else:
            print(f"warn (missing target): {plugin_id} -> {target}", file=sys.stderr)
    elif plugin_type == "git":
        repo = plugin["repository"]
        rev = plugin.get("revision")
        print(f"clone: {plugin_id} ({repo})")
        subprocess.check_call(["git", "clone", repo, dest])
        if rev:
            subprocess.check_call(["git", "-C", dest, "checkout", "--quiet", rev])
    else:
        print(f"warn (unknown type {plugin_type}): {plugin_id}", file=sys.stderr)
PY
    ;;

  -h|--help)
    usage
    ;;

  *)
    echo "Unknown subcommand: $COMMAND" >&2
    usage >&2
    exit 1
    ;;
esac
