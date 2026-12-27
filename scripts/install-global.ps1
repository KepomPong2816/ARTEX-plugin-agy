Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Works both in-repo (scripts/install-global.ps1) and inside an extracted release archive (install.ps1).
if (Test-Path (Join-Path $PSScriptRoot "plugin.json")) {
    $srcPlugin = $PSScriptRoot
} else {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $srcPlugin = Join-Path $repoRoot "plugin\artex-sec-guard"
}

$srcExe = Join-Path $srcPlugin "bin\artex-sec-mcp.exe"
$srcManifestPath = Join-Path $srcPlugin "plugin.json"
$srcMcpCfgPath = Join-Path $srcPlugin "mcp_config.json"
$srcHooksCfgPath = Join-Path $srcPlugin "hooks.json"
$destPlugin = Join-Path $env:USERPROFILE ".gemini\config\plugins\artex-sec-guard"

if (-not (Test-Path $srcExe)) {
    throw "Source binary not found: $srcExe. Build artex-sec-mcp.exe first."
}
if (-not (Test-Path $srcManifestPath)) {
    throw "Source manifest not found: $srcManifestPath"
}
if (-not (Test-Path $srcMcpCfgPath)) {
    throw "Source mcp_config.json not found: $srcMcpCfgPath"
}
if (-not (Test-Path $srcHooksCfgPath)) {
    throw "Source hooks.json not found: $srcHooksCfgPath"
}

# Validate source plugin.json before modifying destination directory.
try {
    $srcManifest = Get-Content -Raw -Encoding UTF8 $srcManifestPath | ConvertFrom-Json
} catch {
    throw "Source plugin.json is not valid JSON: $($_.Exception.Message)"
}
if ($srcManifest.name -ne "artex-sec-guard") {
    throw "Unexpected source plugin name: $($srcManifest.name)"
}
if ($srcManifest.disabled -ne $true) {
    throw "Source plugin.json must declare disabled: true."
}

Write-Host "[1/5] Checking token budget (check-budget)..."
& $srcExe check-budget --plugin-dir $srcPlugin --format text
if ($LASTEXITCODE -ne 0) {
    throw "check-budget failed (exit $LASTEXITCODE). Installation aborted."
}

Write-Host "[2/5] Preparing global plugin directory: $destPlugin"
$destRules = Join-Path $destPlugin "rules"
$destBin = Join-Path $destPlugin "bin"
$destAssets = Join-Path $destPlugin "assets"
$destAgents = Join-Path $destPlugin "agents"
$destSkills = Join-Path $destPlugin "skills"

New-Item -ItemType Directory -Force -Path $destPlugin, $destRules, $destBin | Out-Null

# Opportunistically clean up unlocked rotated backups from previous installs.
Get-ChildItem -Path $destBin -Filter "artex-sec-mcp.exe.old.*" -File -ErrorAction SilentlyContinue | ForEach-Object {
    Remove-Item -Force $_.FullName -ErrorAction SilentlyContinue
}

Write-Host "[3/5] Copying plugin files (without touching config.json)..."
Copy-Item -Force $srcManifestPath (Join-Path $destPlugin "plugin.json")
Copy-Item -Force (Join-Path $srcPlugin "README.md") (Join-Path $destPlugin "README.md")
Copy-Item -Force (Join-Path $srcPlugin "rules\AGENTS.md") (Join-Path $destRules "AGENTS.md")

function Sync-Directory {
    param(
        [Parameter(Mandatory = $true)][string]$SourceDir,
        [Parameter(Mandatory = $true)][string]$DestDir
    )
    New-Item -ItemType Directory -Force -Path $DestDir | Out-Null

    $srcFull = [System.IO.Path]::GetFullPath($SourceDir).TrimEnd('\', '/')
    $dstFull = [System.IO.Path]::GetFullPath($DestDir).TrimEnd('\', '/')
    $expectedFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $expectedDirs  = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

    if (Test-Path $srcFull) {
        Get-ChildItem -Path $srcFull -Recurse -Directory -Force | ForEach-Object {
            $rel = $_.FullName.Substring($srcFull.Length).TrimStart('\', '/')
            [void]$expectedDirs.Add($rel)
            $targetDir = Join-Path $dstFull $rel
            if (-not (Test-Path $targetDir)) {
                New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
            }
        }
        Get-ChildItem -Path $srcFull -Recurse -File -Force | ForEach-Object {
            $rel = $_.FullName.Substring($srcFull.Length).TrimStart('\', '/')
            [void]$expectedFiles.Add($rel)
            $targetFile = Join-Path $dstFull $rel
            $parentDir = Split-Path -Parent $targetFile
            if (-not (Test-Path $parentDir)) {
                New-Item -ItemType Directory -Force -Path $parentDir | Out-Null
            }
            Copy-Item -Force $_.FullName $targetFile -ErrorAction Stop
        }
    }

    # Prune only stale files first, then stale empty directories deepest-first.
    Get-ChildItem -Path $dstFull -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
        $rel = $_.FullName.Substring($dstFull.Length).TrimStart('\', '/')
        if (-not $expectedFiles.Contains($rel)) {
            try {
                Remove-Item -Force $_.FullName -ErrorAction Stop
            } catch {
                Write-Warning "Could not remove stale file '$($_.FullName)': $($_.Exception.Message)"
            }
        }
    }
    Get-ChildItem -Path $dstFull -Recurse -Directory -Force -ErrorAction SilentlyContinue |
        Sort-Object { $_.FullName.Length } -Descending |
        ForEach-Object {
            $rel = $_.FullName.Substring($dstFull.Length).TrimStart('\', '/')
            if (-not $expectedDirs.Contains($rel)) {
                $remaining = Get-ChildItem -Path $_.FullName -Force -ErrorAction SilentlyContinue
                if (-not $remaining) {
                    try {
                        Remove-Item -Force $_.FullName -ErrorAction Stop
                    } catch {
                        Write-Warning "Could not remove stale directory '$($_.FullName)': $($_.Exception.Message)"
                    }
                }
            }
        }
}

# Copy assets/ (in-place sync, safe with Windows directory watchers).
$srcAssets = Join-Path $srcPlugin "assets"
if (Test-Path $srcAssets) {
    Sync-Directory -SourceDir $srcAssets -DestDir $destAssets
} elseif (Test-Path $destAssets) {
    try {
        Remove-Item -Recurse -Force $destAssets -ErrorAction Stop
    } catch {
        Write-Warning "Could not remove stale assets directory '$destAssets': $($_.Exception.Message)"
    }
}

# Copy binary; rotate with unique suffix if Windows locks the running executable.
$destExe = Join-Path $destBin "artex-sec-mcp.exe"
try {
    Copy-Item -Force $srcExe $destExe -ErrorAction Stop
} catch {
    $stamp = Get-Date -Format "yyyyMMddHHmmss"
    $oldExe = "$destExe.old.$stamp-$PID"
    Write-Host "  Note: existing binary is locked; rotating to $(Split-Path -Leaf $oldExe)"
    Move-Item -Force $destExe $oldExe
    Copy-Item -Force $srcExe $destExe -ErrorAction Stop
}

# Expand ${PLUGIN_ROOT} to JSON-escaped absolute path in mcp_config.json and hooks.json (UTF-8 without BOM).
$escapedDest = $destPlugin.Replace('\', '\\').Replace('"', '\"')
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$srcMcpCfg = Get-Content -Raw -Encoding UTF8 $srcMcpCfgPath
$resolvedMcpCfg = $srcMcpCfg.Replace('${PLUGIN_ROOT}', $escapedDest)
$destMcpCfgPath = Join-Path $destPlugin "mcp_config.json"
[System.IO.File]::WriteAllText($destMcpCfgPath, $resolvedMcpCfg, $utf8NoBom)

$srcHooksCfg = Get-Content -Raw -Encoding UTF8 $srcHooksCfgPath
$resolvedHooksCfg = $srcHooksCfg.Replace('${PLUGIN_ROOT}', $escapedDest)
$destHooksCfgPath = Join-Path $destPlugin "hooks.json"
[System.IO.File]::WriteAllText($destHooksCfgPath, $resolvedHooksCfg, $utf8NoBom)

# Sync agents/ in-place (avoids Windows watcher locks while pruning stale entries).
$srcAgents = Join-Path $srcPlugin "agents"
Sync-Directory -SourceDir $srcAgents -DestDir $destAgents

# Sync skills/ in-place (avoids Windows watcher locks while pruning stale entries).
$srcSkills = Join-Path $srcPlugin "skills"
Sync-Directory -SourceDir $srcSkills -DestDir $destSkills

Write-Host "[4/5] Verifying manifest, SHA-256, mcp_config.json, hooks.json, assets, agents, and skills..."
$destManifestPath = Join-Path $destPlugin "plugin.json"
$manifest = Get-Content -Raw -Encoding UTF8 $destManifestPath | ConvertFrom-Json
if ($manifest.name -ne "artex-sec-guard") {
    throw "Installed manifest name mismatch: $($manifest.name)"
}
if ($manifest.disabled -ne $true) {
    throw "Installed manifest must declare disabled: true."
}

$srcHash = (Get-FileHash -Algorithm SHA256 $srcExe).Hash.ToLowerInvariant()
$dstHash = (Get-FileHash -Algorithm SHA256 $destExe).Hash.ToLowerInvariant()
if ($srcHash -ne $dstHash) {
    throw "Binary SHA-256 mismatch: src=$srcHash dst=$dstHash"
}

$destMcpRaw = Get-Content -Raw -Encoding UTF8 $destMcpCfgPath
if ($destMcpRaw -match '\$\{PLUGIN_ROOT\}') {
    throw 'Installed mcp_config.json still contains unexpanded ${PLUGIN_ROOT}.'
}
$mcpCfg = $destMcpRaw | ConvertFrom-Json
$mcpCmd = $mcpCfg.mcpServers.mcp.command
if (-not (Test-Path $mcpCmd)) {
    throw "MCP command binary not found: $mcpCmd"
}

$destHooksRaw = Get-Content -Raw -Encoding UTF8 $destHooksCfgPath
if ($destHooksRaw -match '\$\{PLUGIN_ROOT\}') {
    throw 'Installed hooks.json still contains unexpanded ${PLUGIN_ROOT}.'
}
$hooksCfg = $destHooksRaw | ConvertFrom-Json
$hookCmdCount = 0
foreach ($groupProp in $hooksCfg.PSObject.Properties) {
    foreach ($eventProp in $groupProp.Value.PSObject.Properties) {
        foreach ($entry in $eventProp.Value) {
            foreach ($hook in $entry.hooks) {
                $cmdStr = [string]$hook.command
                if ($cmdStr -match '^\s*"([^"]+)"') {
                    $hookBin = $Matches[1]
                } else {
                    $hookBin = ($cmdStr.Trim() -split '\s+', 2)[0]
                }
                if (-not (Test-Path $hookBin)) {
                    throw "Hook binary not found: $hookBin"
                }
                $hookCmdCount++
            }
        }
    }
}
if ($hookCmdCount -eq 0) {
    throw "Installed hooks.json contains no valid hook commands."
}

# Opportunistic cleanup after successful install as well.
Get-ChildItem -Path $destBin -Filter "artex-sec-mcp.exe.old.*" -File -ErrorAction SilentlyContinue | ForEach-Object {
    Remove-Item -Force $_.FullName -ErrorAction SilentlyContinue
}

$agentCount = @(Get-ChildItem -Path $destAgents -Filter "*.md" -File).Count
$skillCount = @(Get-ChildItem -Path $destSkills -Filter "SKILL.md" -Recurse -File).Count
$hasAssets = Test-Path (Join-Path $destAssets "logo.svg")

Write-Host "[5/5] OK: artex-sec-guard installed to $destPlugin"
Write-Host "  disabled : $($manifest.disabled)"
Write-Host "  version  : $($manifest.version)"
Write-Host "  logo     : $hasAssets"
Write-Host "  hooks    : $hookCmdCount"
Write-Host "  agents   : $agentCount"
Write-Host "  skills   : $skillCount"
Write-Host "  SHA-256  : $dstHash"
