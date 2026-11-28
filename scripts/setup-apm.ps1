$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$environment = Join-Path $repoRoot '.tools\apm'
$python = Join-Path $environment 'Scripts\python.exe'
$requirements = Join-Path $repoRoot 'requirements-apm.txt'

if (-not (Test-Path -LiteralPath $python)) {
    & python -c "import sys; sys.exit(0 if sys.version_info >= (3, 11) else 'APM requires Python 3.11 or newer')"
    if ($LASTEXITCODE -ne 0) {
        throw 'Python 3.11 or newer is required to create the local APM environment.'
    }

    & python -m venv $environment
    if ($LASTEXITCODE -ne 0) {
        throw 'Failed to create the repository-local APM environment.'
    }
}

& $python -m pip install --disable-pip-version-check -r $requirements
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to install the pinned APM requirements.'
}

& (Join-Path $environment 'Scripts\apm.exe') --version
if ($LASTEXITCODE -ne 0) {
    throw 'The repository-local APM executable failed to start.'
}
