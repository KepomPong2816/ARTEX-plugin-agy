#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Works both in-repo (scripts/install-global.sh) and inside an extracted release archive (install.sh).
if [[ -f "${SCRIPT_DIR}/plugin.json" ]]; then
  SRC_PLUGIN="${SCRIPT_DIR}"
else
  REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
  SRC_PLUGIN="${REPO_ROOT}/plugin/artex-sec-guard"
fi

SRC_BIN="${SRC_PLUGIN}/bin/artex-sec-mcp"
SRC_MANIFEST="${SRC_PLUGIN}/plugin.json"
SRC_MCP_CFG="${SRC_PLUGIN}/mcp_config.json"
SRC_HOOKS_CFG="${SRC_PLUGIN}/hooks.json"
DEST_PLUGIN="${HOME}/.gemini/config/plugins/artex-sec-guard"

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print tolower($1)}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print tolower($1)}'
  else
    echo "unavailable"
  fi
}

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

validate_manifest() {
  local file="$1"
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$file" <<'PY'
import json, sys
with open(sys.argv[1], "r", encoding="utf-8") as f:
    m = json.load(f)
if m.get("name") != "artex-sec-guard":
    raise SystemExit(f"Unexpected plugin name: {m.get('name')}")
if m.get("disabled") is not True:
    raise SystemExit("plugin.json must declare disabled: true")
print(m.get("version", ""))
PY
  elif command -v node >/dev/null 2>&1; then
    node -e '
const fs = require("fs");
const m = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
if (m.name !== "artex-sec-guard") throw new Error("Unexpected plugin name: " + m.name);
if (m.disabled !== true) throw new Error("plugin.json must declare disabled: true");
console.log(m.version || "");
' "$file"
  elif command -v jq >/dev/null 2>&1; then
    local name disabled
    name="$(jq -r '.name' "$file")"
    disabled="$(jq -r '.disabled' "$file")"
    if [[ "$name" != "artex-sec-guard" ]]; then
      echo "Unexpected plugin name: ${name}" >&2
      exit 1
    fi
    if [[ "$disabled" != "true" ]]; then
      echo "plugin.json must declare disabled: true" >&2
      exit 1
    fi
    jq -r '.version // ""' "$file"
  else
    echo "Error: python3, node, or jq is required to validate plugin.json." >&2
    exit 1
  fi
}

rewrite_config() {
  local src="$1"
  local dst="$2"
  local dest_root="$3"
  local dest_bin="$4"

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$src" "$dst" "$dest_root" "$dest_bin" <<'PY'
import json, sys
src, dst, dest_root, dest_bin = sys.argv[1:5]
with open(src, "r", encoding="utf-8") as f:
    data = json.load(f)

def rewrite(val):
    if isinstance(val, str):
        for pat in (
            "${PLUGIN_ROOT}\\bin\\artex-sec-mcp.exe",
            "${PLUGIN_ROOT}/bin/artex-sec-mcp.exe",
            "${PLUGIN_ROOT}/bin/artex-sec-mcp",
        ):
            val = val.replace(pat, dest_bin)
        val = val.replace("${PLUGIN_ROOT}", dest_root)
        return val
    if isinstance(val, list):
        return [rewrite(x) for x in val]
    if isinstance(val, dict):
        return {k: rewrite(v) for k, v in val.items()}
    return val

out = json.dumps(rewrite(data), indent=2) + "\n"
if "${PLUGIN_ROOT}" in out:
    raise SystemExit(f"Unexpanded ${{PLUGIN_ROOT}} remains in {dst}")
with open(dst, "w", encoding="utf-8", newline="\n") as f:
    f.write(out)
PY
  else
    local esc_root esc_bin content p1 p2 p3 p4
    esc_root="$(json_escape "${dest_root}")"
    esc_bin="$(json_escape "${dest_bin}")"
    # shellcheck disable=SC2016 # intentional literal placeholder; must not expand under set -euo pipefail
    p1='${PLUGIN_ROOT}\\bin\\artex-sec-mcp.exe'
    # shellcheck disable=SC2016 # intentional literal placeholder; must not expand under set -euo pipefail
    p2='${PLUGIN_ROOT}/bin/artex-sec-mcp.exe'
    # shellcheck disable=SC2016 # intentional literal placeholder; must not expand under set -euo pipefail
    p3='${PLUGIN_ROOT}/bin/artex-sec-mcp'
    # shellcheck disable=SC2016 # intentional literal placeholder; must not expand under set -euo pipefail
    p4='${PLUGIN_ROOT}'
    content="$(cat "$src")"
    content="${content//"$p1"/$esc_bin}"
    content="${content//"$p2"/$esc_bin}"
    content="${content//"$p3"/$esc_bin}"
    content="${content//"$p4"/$esc_root}"
    if [[ "$content" == *"$p4"* ]]; then
      echo "Error: unexpanded \${PLUGIN_ROOT} remains in ${dst}" >&2
      exit 1
    fi
    printf '%s\n' "$content" > "$dst"
  fi
}

verify_configs() {
  local mcp_cfg="$1"
  local hooks_cfg="$2"
  local expected_bin="$3"

  # shellcheck disable=SC2016 # intentional literal placeholder check
  if grep -Fq '${PLUGIN_ROOT}' "$mcp_cfg"; then
    echo "Error: ${mcp_cfg} still contains \${PLUGIN_ROOT}" >&2
    exit 1
  fi
  # shellcheck disable=SC2016 # intentional literal placeholder check
  if grep -Fq '${PLUGIN_ROOT}' "$hooks_cfg"; then
    echo "Error: ${hooks_cfg} still contains \${PLUGIN_ROOT}" >&2
    exit 1
  fi
  if [[ ! -x "$expected_bin" ]]; then
    echo "Error: installed binary is missing or not executable: ${expected_bin}" >&2
    exit 1
  fi

  if command -v python3 >/dev/null 2>&1; then
    python3 - "$mcp_cfg" "$hooks_cfg" <<'PY'
import json, os, shlex, sys
mcp_path, hooks_path = sys.argv[1:3]
with open(mcp_path, "r", encoding="utf-8") as f:
    mcp_data = json.load(f)
cmd = mcp_data["mcpServers"]["mcp"]["command"]
if not (os.path.isfile(cmd) and os.access(cmd, os.X_OK)):
    raise SystemExit(f"MCP command binary missing or not executable: {cmd}")
if cmd.endswith(".exe"):
    raise SystemExit(f"MCP command must not end with .exe on Unix: {cmd}")

with open(hooks_path, "r", encoding="utf-8") as f:
    hooks_data = json.load(f)
count = 0
for group in hooks_data.values():
    for entries in group.values():
        for entry in entries:
            for hook in entry.get("hooks", []):
                parts = shlex.split(hook["command"])
                if not parts:
                    raise SystemExit("Empty hook command")
                hbin = parts[0]
                if not (os.path.isfile(hbin) and os.access(hbin, os.X_OK)):
                    raise SystemExit(f"Hook binary missing or not executable: {hbin}")
                if hbin.endswith(".exe"):
                    raise SystemExit(f"Hook binary must not end with .exe on Unix: {hbin}")
                count += 1
if count == 0:
    raise SystemExit("hooks.json contains no valid hook commands")
print(count)
PY
  else
    echo "0"
  fi
}

for req in "${SRC_BIN}" "${SRC_MANIFEST}" "${SRC_MCP_CFG}" "${SRC_HOOKS_CFG}"; do
  if [[ ! -f "${req}" ]]; then
    echo "Error: required source file not found: ${req}" >&2
    exit 1
  fi
done
chmod +x "${SRC_BIN}"

VERSION="$(validate_manifest "${SRC_MANIFEST}")"

echo "[1/5] Checking token budget (check-budget)..."
"${SRC_BIN}" check-budget --plugin-dir "${SRC_PLUGIN}" --format text

echo "[2/5] Preparing global plugin directory: ${DEST_PLUGIN}"
mkdir -p "${DEST_PLUGIN}/rules" "${DEST_PLUGIN}/bin"

echo "[3/5] Copying plugin files (without touching config.json)..."
cp -f "${SRC_MANIFEST}" "${DEST_PLUGIN}/plugin.json"
cp -f "${SRC_PLUGIN}/README.md" "${DEST_PLUGIN}/README.md"
cp -f "${SRC_PLUGIN}/rules/AGENTS.md" "${DEST_PLUGIN}/rules/AGENTS.md"

# Copy assets/ (mirrored cleanly).
rm -rf "${DEST_PLUGIN}/assets"
if [[ -d "${SRC_PLUGIN}/assets" ]]; then
  mkdir -p "${DEST_PLUGIN}/assets"
  cp -R "${SRC_PLUGIN}/assets/." "${DEST_PLUGIN}/assets/"
fi

# Atomic binary replacement avoids ETXTBSY if the binary is currently running.
DEST_BIN="${DEST_PLUGIN}/bin/artex-sec-mcp"
TMP_BIN="${DEST_BIN}.tmp.$$"
cp -f "${SRC_BIN}" "${TMP_BIN}"
chmod +x "${TMP_BIN}"
mv -f "${TMP_BIN}" "${DEST_BIN}"

# Rewrite mcp_config.json and hooks.json with absolute Unix binary paths (no .exe).
rewrite_config "${SRC_MCP_CFG}" "${DEST_PLUGIN}/mcp_config.json" "${DEST_PLUGIN}" "${DEST_BIN}"
rewrite_config "${SRC_HOOKS_CFG}" "${DEST_PLUGIN}/hooks.json" "${DEST_PLUGIN}" "${DEST_BIN}"

# Mirror agents/ and skills/ (remove stale files before copying).
rm -rf "${DEST_PLUGIN}/agents" "${DEST_PLUGIN}/skills"
mkdir -p "${DEST_PLUGIN}/agents" "${DEST_PLUGIN}/skills"
if [[ -d "${SRC_PLUGIN}/agents" ]]; then
  cp -R "${SRC_PLUGIN}/agents/." "${DEST_PLUGIN}/agents/"
fi
if [[ -d "${SRC_PLUGIN}/skills" ]]; then
  cp -R "${SRC_PLUGIN}/skills/." "${DEST_PLUGIN}/skills/"
fi

echo "[4/5] Verifying installed manifest, binary SHA-256, and configs..."
validate_manifest "${DEST_PLUGIN}/plugin.json" >/dev/null
SRC_HASH="$(sha256_file "${SRC_BIN}")"
DST_HASH="$(sha256_file "${DEST_BIN}")"
if [[ "${SRC_HASH}" != "${DST_HASH}" ]]; then
  echo "Error: SHA-256 mismatch: src=${SRC_HASH} dst=${DST_HASH}" >&2
  exit 1
fi
HOOK_COUNT="$(verify_configs "${DEST_PLUGIN}/mcp_config.json" "${DEST_PLUGIN}/hooks.json" "${DEST_BIN}")"
AGENT_COUNT="$(find "${DEST_PLUGIN}/agents" -maxdepth 1 -name '*.md' -type f | wc -l | tr -d ' ')"
SKILL_COUNT="$(find "${DEST_PLUGIN}/skills" -name 'SKILL.md' -type f | wc -l | tr -d ' ')"
HAS_LOGO="false"
[[ -f "${DEST_PLUGIN}/assets/logo.svg" ]] && HAS_LOGO="true"

echo "[5/5] OK: artex-sec-guard installed to ${DEST_PLUGIN}"
echo "  disabled : true"
echo "  version  : ${VERSION}"
echo "  logo     : ${HAS_LOGO}"
echo "  hooks    : ${HOOK_COUNT}"
echo "  agents   : ${AGENT_COUNT}"
echo "  skills   : ${SKILL_COUNT}"
echo "  SHA-256  : ${DST_HASH}"
