# Windows PowerShell 5.1. Test doubles live only in a temporary directory.
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:RUNNER_TEMP ('Asgarx tests ' + [guid]::NewGuid())
$null = New-Item -ItemType Directory -Path $root
$env:TEST_HOME = $root
$batch = Get-Content .\Installer-Asgarx.cmd -Raw
if ($batch.Contains('Read-Host ') -or $batch.Contains('Taper OUI')) { throw 'Unexpected confirmation' }
$blocks = ($batch -replace '\^\r?\n','') -split '\r?\n' | Where-Object { $_.StartsWith('"%PS%"') }
if ($blocks.Count -ne 3) { throw 'Launcher structure changed.' }
foreach ($block in $blocks) {
    if ($block.Length -gt 7800) { throw 'CMD line too long.' }
    $code = ($block -split '-Command ',2)[1] -replace '"',''
    $null = [scriptblock]::Create($code)
}
$script = Join-Path $root 'Installer-Asgarx-1.0.3.cmd'
$old = '$exe=Join-Path $env:ProgramFiles ''RustDesk\RustDesk.exe'';'
if ($batch.Split(@($old),[StringSplitOptions]::None).Count -ne 3) { throw 'Unexpected path' }
# Only launch the local fixture. No service, downloads, real client or remote sessions.
$batch = $batch.Replace($old, '. (Join-Path $env:TEST_HOME ''Mocks.ps1''); $exe=Join-Path $env:TEST_HOME ''Fixture.exe'';')
$batch = $batch.Replace('Invoke-RestMethod ', 'Throw-NoNetwork ').Replace('Invoke-WebRequest ', 'Throw-NoNetwork ')
$batch = $batch.Replace('Start-Process -FilePath $file','Throw-NoInstall -FilePath $file')
$batch = $batch.Replace('pause', 'rem pause')
Set-Content -Encoding Ascii -Path $script -Value $batch
Copy-Item tests\Mocks.ps1 $root
Add-Type -Path (Resolve-Path tests\Fixture.cs) -OutputAssembly (Join-Path $root 'Fixture.exe') -OutputType ConsoleApplication

function Scenario($name,$success,$pattern,$writes) {
    $env:CASE_DIR = Join-Path $root $name
    $env:CASE_NAME = $name
    $null = New-Item -ItemType Directory -Path $env:CASE_DIR
    $out = & $script admin
    $code = $LASTEXITCODE
    $out | Write-Host
    if (($code -eq 0) -ne $success -or !($out -match $pattern) -or !($out -match 'Reparation sans reinstallation')) {
        throw "$name unexpected status $code"
    }
    $log = Join-Path $env:CASE_DIR 'writes'
    $count = if (Test-Path $log) { @(Get-Content $log).Count } else { 0 }
    if ($count -ne $writes) { throw "$name wrote $count options instead of $writes" }
    if ($success) {
        $contents = Get-Content (Join-Path $env:CASE_DIR 'windows\ServiceProfiles\LocalService\AppData\Roaming\RustDesk\config\RustDesk2.toml') -Raw
        foreach ($entry in @("custom-rendezvous-server = 'support.srv1.asgarx.com'", "relay-server = 'support.srv1.asgarx.com'", "api-server = 'https://support.srv1.asgarx.com'", "key = 'kDLZ+kRe2YK7MqtE2M2fBzUwg3qkUANjtdNp20S8w9o='", "allow-websocket = 'Y'", "approve-mode = 'click'", "allow-auto-update = 'Y'", "other = 'keep'")) {
            if (!$contents.Contains($entry)) { throw "$name missing fixture value" }
        }
        $out2 = & $script admin
        if ($LASTEXITCODE -ne 0 -or @(Get-Content $log).Count -ne $writes) { throw 'Repair not idempotent' }
    }
    Write-Host "PASS $name"
}
Scenario empty $true '7 reglages verifies' 7
Scenario userBlank $true 'profil/custom-rendezvous-server' 14
Scenario retry $true '7 reglages verifies' 8
Scenario conflict $false 'Configuration differente' 0
Scenario noHost $false 'indisponible' 0
Scenario noPersist $false 'service/custom-rendezvous-server' 21
Scenario untrusted $false 'Signature de RustDesk' 0
if (Get-Service RustDesk -ErrorAction SilentlyContinue) { throw 'Unexpected real service' }
exit 0
