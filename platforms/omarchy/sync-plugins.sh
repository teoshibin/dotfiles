#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PLUGINS_DIR="${OMARCHY_PLUGINS_DIR:-$HOME/.config/omarchy/plugins}"
INVENTORY_FILE="${OMARCHY_PLUGINS_INVENTORY:-$SCRIPT_DIR/plugins.json}"

usage() {
  cat <<EOF
Usage: $(basename "$0") <snapshot|install> [--plugins-dir DIR] [--inventory FILE]

Subcommands:
  snapshot   Scan Omarchy plugins directory and refresh platforms/omarchy/plugins.json
  install    Install missing plugins from platforms/omarchy/plugins.json into the plugins directory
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
      if [[ $# -lt 2 || -z "${2:-}" ]]; then
        echo "Error: --plugins-dir requires a value" >&2
        usage >&2
        exit 1
      fi
      PLUGINS_DIR="$2"
      shift 2
      ;;
    --inventory)
      if [[ $# -lt 2 || -z "${2:-}" ]]; then
        echo "Error: --inventory requires a value" >&2
        usage >&2
        exit 1
      fi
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
    if name.startswith("."):
        continue
    path = os.path.join(plugins_dir, name)
    if os.path.islink(path):
        plugins.append({
            "id": name,
            "type": "symlink",
            "target": os.readlink(path),
        })
    elif os.path.isdir(os.path.join(path, ".git")):
        url_proc = subprocess.run(
            ["git", "-C", path, "remote", "get-url", "origin"],
            capture_output=True,
            text=True,
        )
        if url_proc.returncode != 0 or not url_proc.stdout.strip():
            print(f"warn (skipping, no origin remote): {name}", file=sys.stderr)
            continue
        rev_proc = subprocess.run(
            ["git", "-C", path, "rev-parse", "HEAD"],
            capture_output=True,
            text=True,
        )
        if rev_proc.returncode != 0 or not rev_proc.stdout.strip():
            print(f"warn (skipping, unreadable HEAD): {name}", file=sys.stderr)
            continue
        plugins.append({
            "id": name,
            "type": "git",
            "repository": url_proc.stdout.strip(),
            "revision": rev_proc.stdout.strip(),
        })
    elif os.path.isdir(path):
        print(f"warn (skipping non-git directory): {name}", file=sys.stderr)

payload = {
    "purpose": "Installed Omarchy plugin inventory. Managed via platforms/omarchy/sync-plugins.sh.",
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
import shutil
import subprocess
import sys
import tempfile

plugins_dir, inventory_file = sys.argv[1], sys.argv[2]

with open(inventory_file, "r", encoding="utf-8") as fh:
    data = json.load(fh)

failures = 0

for plugin in data.get("plugins", []):
    plugin_id = plugin["id"]
    dest = os.path.join(plugins_dir, plugin_id)
    plugin_type = plugin.get("type", "git")

    if os.path.lexists(dest):
        if plugin_type == "git":
            pinned = plugin.get("revision")
            if pinned and os.path.isdir(os.path.join(dest, ".git")):
                rev_proc = subprocess.run(
                    ["git", "-C", dest, "rev-parse", "HEAD"],
                    capture_output=True,
                    text=True,
                )
                if rev_proc.returncode == 0:
                    current = rev_proc.stdout.strip()
                    if current != pinned:
                        print(
                            f"warn (revision mismatch): {plugin_id} is at {current}, pinned {pinned}",
                            file=sys.stderr,
                        )
                    else:
                        print(f"skip (up-to-date): {plugin_id}")
                else:
                    print(f"warn (unreadable HEAD): {plugin_id}", file=sys.stderr)
            else:
                print(f"warn (exists, not a git repo): {plugin_id}", file=sys.stderr)
        elif plugin_type == "symlink":
            expected = plugin.get("target")
            if os.path.islink(dest) and expected and os.readlink(dest) != expected:
                print(
                    f"warn (symlink mismatch): {plugin_id} -> {os.readlink(dest)} (expected {expected})",
                    file=sys.stderr,
                )
            else:
                print(f"skip (exists): {plugin_id}")
        else:
            print(f"skip (exists): {plugin_id}")
        continue

    if plugin_type == "symlink":
        target = plugin["target"]
        if os.path.exists(target):
            try:
                os.symlink(target, dest)
                print(f"linked: {plugin_id} -> {target}")
            except OSError as exc:
                print(f"error (symlink failed): {plugin_id}: {exc}", file=sys.stderr)
                failures += 1
        else:
            print(f"warn (missing target): {plugin_id} -> {target}", file=sys.stderr)
    elif plugin_type == "git":
        repo = plugin["repository"]
        rev = plugin.get("revision")
        tmp_parent = tempfile.mkdtemp(prefix=f".{plugin_id}.tmp-", dir=plugins_dir)
        tmp_repo = os.path.join(tmp_parent, plugin_id)
        try:
            print(f"clone: {plugin_id} ({repo})")
            subprocess.run(["git", "clone", repo, tmp_repo], check=True)
            if rev:
                subprocess.run(["git", "-C", tmp_repo, "checkout", "--quiet", rev], check=True)
            os.rename(tmp_repo, dest)
        except (subprocess.CalledProcessError, OSError) as exc:
            print(f"error (install failed): {plugin_id}: {exc}", file=sys.stderr)
            failures += 1
        finally:
            if os.path.exists(tmp_parent):
                shutil.rmtree(tmp_parent, ignore_errors=True)
    else:
        print(f"warn (unknown type {plugin_type}): {plugin_id}", file=sys.stderr)

if failures:
    print(f"Completed with {failures} failure(s)", file=sys.stderr)
    sys.exit(1)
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
