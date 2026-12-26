# Workspace setup: check out the shared submodules and the named games (default: those workspace.toml enables), then `ws setup` installs diffzilla, the
# toolchains and the originals from hash-pinned packs, renders the MCP config, exports the reference and runs ws doctor.
#   .\setup.ps1 [-Packs DIR] [-NoReference] [game ...]
# Packs default to local\packs (copy them there, or pass -Packs). Rerunning is safe: installed parts are skipped.
# Native commands report failure through $LASTEXITCODE; Windows PowerShell 5.1 would treat git's progress output on stderr as an
# error under 'Stop', so only cmdlets stop on errors here.
param([string]$Packs, [switch]$NoReference, [Parameter(ValueFromRemainingArguments)][string[]]$Games)
$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot

foreach ($tool in 'git', 'python') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "$tool is required on PATH" }
}
$version = python -c "import sys; print('%d.%d' % sys.version_info[:2])"
if ($version -ne '3.13') { throw "Python 3.13 is required on PATH (found $version): the diffzilla MCP packages are built for it" }

git submodule update --init rules toolkit libs/vqalib
if ($LASTEXITCODE) { throw 'git submodule update failed for rules/toolkit/libs/vqalib' }

if ($Games) { $enabled = $Games -join ' ' } else {
    $enabled = python -c "import tomllib; print(' '.join(tomllib.load(open('workspace.toml', 'rb')).get('setup', {}).get('games', [])))"
}
foreach ($game in $enabled.Split(' ', [StringSplitOptions]::RemoveEmptyEntries)) {
    # Game submodules are update=none by default: game checkouts are optional, and a clone works without them.
    git -c submodule."games/$game".update=checkout submodule update --init "games/$game"
    if ($LASTEXITCODE) { throw "games/$game could not be checked out (not published yet, or no access)" }
}

New-Item -ItemType Directory -Force local | Out-Null
$arguments = @('-B', 'toolkit/ws.py', 'setup')
if ($Packs) { $arguments += @('--packs', $Packs) }
if ($NoReference) { $arguments += '--no-reference' }
if ($Games) { $arguments += $Games }
python @arguments
exit $LASTEXITCODE
