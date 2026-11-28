# Run only when database SQL changes; -Force is for the final release audit.
# Uses a fresh unlinked local Supabase workspace. Never targets a hosted project.
param([switch]$Force)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$sourceSql = @(Get-ChildItem -LiteralPath (Join-Path $projectRoot 'supabase/migrations') -Filter '*.sql' -File)
$sourceSql += @(Get-ChildItem -LiteralPath (Join-Path $projectRoot 'supabase/tests/database') -Filter '*.sql' -File)
$sourceSql += Get-Item -LiteralPath (Join-Path $projectRoot 'supabase/verify_schema.sql')
$hashInput = ($sourceSql | Sort-Object FullName | ForEach-Object { $_.Name + ':' + (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash }) -join "`n"
$sha = [System.Security.Cryptography.SHA256]::Create()
try { $fingerprint = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($hashInput))) } finally { $sha.Dispose() }
$stampPath = Join-Path $projectRoot 'build/database-test-success.json'
if (-not $Force -and (Test-Path -LiteralPath $stampPath)) {
  $previous = Get-Content -LiteralPath $stampPath -Raw | ConvertFrom-Json
  if ($previous.fingerprint -eq $fingerprint) {
    Write-Output 'UNCHANGED: reusing the last successful local SQL test run.'
    exit 0
  }
}
$missing = @('supabase', 'docker') | Where-Object { -not (Get-Command $_ -ErrorAction SilentlyContinue) }
if ($missing) {
  Write-Output ('NOT VERIFIED: local database testing needs ' + ($missing -join ', ') + '. No production connection was attempted.')
  exit 2
}
# A unique project prevents resetting or stopping another local development DB.
$testRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot ('build/database-tests/' + [Guid]::NewGuid().ToString('N'))))
$allowedRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot 'build/database-tests')) + [IO.Path]::DirectorySeparatorChar
if (-not $testRoot.StartsWith($allowedRoot, [StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe local test path.' }
New-Item -ItemType Directory -Path $testRoot -Force | Out-Null
function Invoke-LocalCli([string[]]$CliArguments, [string]$Stage) {
  # start/status may print LOCAL credentials: keep CLI output out of reports/logs.
  $captured = @(& supabase @CliArguments 2>&1)
  if ($LASTEXITCODE -ne 0) { throw ('Local database test failed at ' + $Stage + '. No success stamp written.') }
  Write-Output ($Stage + ': OK')
}
$started = $false
try {
  Invoke-LocalCli -CliArguments @('init', '--workdir', $testRoot, '--yes') -Stage 'Initialize isolated local project'
  $stageSql = Join-Path $testRoot 'supabase'
  New-Item -ItemType Directory -Path (Join-Path $stageSql 'migrations'), (Join-Path $stageSql 'tests/database') -Force | Out-Null
  Copy-Item -Path (Join-Path $projectRoot 'supabase/migrations/*.sql') -Destination (Join-Path $stageSql 'migrations')
  Copy-Item -Path (Join-Path $projectRoot 'supabase/tests/database/*.sql') -Destination (Join-Path $stageSql 'tests/database')
  # No .env, cloud config, link metadata or production credentials are copied.
  $started = $true
  Invoke-LocalCli -CliArguments @('start', '--workdir', $testRoot) -Stage 'Start isolated local stack'
  Invoke-LocalCli -CliArguments @('db', 'reset', '--local', '--workdir', $testRoot) -Stage 'Apply local migrations'
  Invoke-LocalCli -CliArguments @('test', 'db', '--local', '--workdir', $testRoot) -Stage 'Run pgTAP as authenticated A and B'
  @{ fingerprint = $fingerprint; verified_at_utc = [DateTime]::UtcNow.ToString('o'); environment = 'isolated-local' } | ConvertTo-Json | Set-Content -LiteralPath $stampPath -Encoding utf8
  Write-Output 'VERIFIED: SQL tests passed locally. Production database was not tested or modified.'
} finally {
  if ($started) {
    $cleanupOutput = @(& supabase stop --no-backup --workdir $testRoot 2>&1)
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Local test stack cleanup needs checking; cloud was not targeted.' }
  }
}
