@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "ASGARX_VERSION=1.0.2"
title Asgarx Support %ASGARX_VERSION% - Installation de RustDesk
echo ASGARX SUPPORT WINDOWS  v%ASGARX_VERSION%
echo Fichier : "%~nx0"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PS=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
set "ASGARX_CHECK="
set "ASGARX_PROBE="
if /I "%~1"=="--diagnostic" set "ASGARX_PROBE=1"
if /I "%~1"=="--diagnostic-admin" (
  set "ASGARX_PROBE=1"
  goto install
)
if /I "%~1"=="--check-admin" set "ASGARX_CHECK=1"
if defined ASGARX_CHECK goto install
if /I "%~1"=="admin" goto install
set "ASGARX_FILE=%~f0"
echo Serveur : support.srv1.asgarx.com - Accord local pour chaque session.
if defined ASGARX_PROBE echo Diagnostic sans installation.
echo Confirmez la demande administrateur de Windows.
"%PS%" -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; try {" ^
  "$arg='admin'; if ($env:ASGARX_PROBE) { $arg='--diagnostic-admin' };" ^
  "$p=Start-Process -FilePath $env:ASGARX_FILE -ArgumentList $arg -Verb RunAs -PassThru;" ^
  "if ($env:ASGARX_PROBE) { if (-not $p.WaitForExit(180000)) { throw 'Delai de diagnostic depasse.' }; if ($p.ExitCode -ne 42) { throw ('Diagnostic en echec, code '+$p.ExitCode) }; Write-Host 'ASGARX_LAUNCH_SHA256_SIGNATURE_OK' }" ^
  "} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
if errorlevel 1 goto failed
exit /b 0

:install
cd /d "%SystemRoot%\System32"
echo [1/4] Verification des droits administrateur...
"%PS%" -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; try {" ^
  "if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { throw 'Windows x64 requis.' };" ^
  "$id=[Security.Principal.WindowsIdentity]::GetCurrent();" ^
  "if (-not ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Droits administrateur absents. Clic droit sur le fichier puis Executer en tant qu administrateur.' };" ^
  "Write-Host 'Droits administrateur confirmes.' -ForegroundColor Green;" ^
  "if ($env:ASGARX_CHECK -eq '1') { Write-Host 'ASGARX_ADMIN_OK'; exit 0 };" ^
  "$server='support.srv1.asgarx.com'; $publicKey='kDLZ+kRe2YK7MqtE2M2fBzUwg3qkUANjtdNp20S8w9o=';" ^
  "$exe=Join-Path $env:ProgramFiles 'RustDesk\RustDesk.exe';" ^
  "if ((Test-Path $exe) -or (Get-Service RustDesk -ErrorAction SilentlyContinue) -or (Get-Process RustDesk -ErrorAction SilentlyContinue)) { throw 'RustDesk deja present ou actif. Configuration existante preservee.' };" ^
  "if (-not $env:ASGARX_PROBE) {" ^
  "Write-Host 'Installation du service RustDesk pour assistance avec accord local sur' $server;" ^
  "if ((Read-Host 'Taper OUI pour confirmer') -ne 'OUI') { throw 'Installation annulee.' };" ^
  "};" ^
  "Write-Host '[2/4] Recherche et verification de RustDesk...';" ^
  "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;" ^
  "$r=Invoke-RestMethod 'https://api.github.com/repos/rustdesk/rustdesk/releases/latest' -TimeoutSec 45;" ^
  "$v=$r.tag_name; if ($r.draft -or $r.prerelease -or $v -notmatch '^[0-9]+[.][0-9]+[.][0-9]+$' -or [version]$v -lt [version]'1.5.5') { throw 'Version incompatible.' };" ^
  "$name='rustdesk-'+$v+'-x86_64.exe'; $url='https://github.com/rustdesk/rustdesk/releases/download/'+$v+'/'+$name;" ^
  "$a=@($r.assets | Where-Object { $_.name -ceq $name -and $_.browser_download_url -ceq $url });" ^
  "if ($a.Count -ne 1 -or $a[0].digest -notmatch '^sha256:[a-f0-9]{64}$') { throw 'Installateur ou SHA-256 manquant.' };" ^
  "$dir=New-Item -ItemType Directory -Path (Join-Path $env:ProgramFiles ([guid]::NewGuid().ToString()));" ^
  "try {" ^
  "$file=Join-Path $dir.FullName $name; Write-Host 'Telechargement de RustDesk' $v;" ^
  "Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $file -TimeoutSec 300;" ^
  "if (('sha256:'+(Get-FileHash $file -Algorithm SHA256).Hash) -ne $a[0].digest) { throw 'SHA-256 incorrect.' };" ^
  "$sig=Get-AuthenticodeSignature -FilePath $file;" ^
  "if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.GetNameInfo('SimpleName',$false) -cne 'Purslane') { throw 'Signature ou editeur incorrect.' };" ^
  "if ($env:ASGARX_PROBE) { Write-Host 'Diagnostic termine. Aucun service installe.'; exit 42 };" ^
  "Write-Host '[3/4] Signature valide. Installation en cours...';" ^
  "$p=Start-Process -FilePath $file -ArgumentList '--silent-install' -PassThru; if (-not $p.WaitForExit(180000)) { throw 'Installation encore en cours apres 3 minutes. Verifier RustDesk.' };" ^
  "if ($p.ExitCode -ne 0) { throw 'Echec de l installation.' }" ^
  "} finally { Remove-Item -LiteralPath $dir.FullName -Recurse -Force };" ^
  "$deadline=(Get-Date).AddSeconds(60);" ^
  "do { Start-Sleep -Seconds 1; $service=Get-Service RustDesk -ErrorAction SilentlyContinue } until ($service -or (Get-Date) -ge $deadline);" ^
  "if (-not $service) { throw 'Service RustDesk introuvable.' };" ^
  "$service.WaitForStatus('Running',[TimeSpan]::FromSeconds(60));" ^
  "function SetOptionProcess([string]$key,[string]$val) {" ^
  "$info=New-Object System.Diagnostics.ProcessStartInfo; $info.FileName=$exe; $info.Arguments=('--option '+$key+' '+$val).Trim();" ^
  "$info.UseShellExecute=$false; $info.RedirectStandardOutput=$true; $proc=[Diagnostics.Process]::Start($info);" ^
  "try { if (-not $proc.WaitForExit(15000) -or $proc.ExitCode -ne 0) { throw ('Echec option '+$key) }; return $proc.StandardOutput.ReadToEnd().Trim() } finally { $proc.Dispose() }" ^
  "};" ^
  "$opts=[ordered]@{'approve-mode'='click';'key'=$publicKey;'api-server'='https://'+$server;'relay-server'=$server;'custom-rendezvous-server'=$server;'allow-websocket'='Y';'allow-auto-update'='Y'};" ^
  "Write-Host '[4/4] Configuration et verification...';" ^
  "foreach ($k in $opts.Keys) { $null=SetOptionProcess $k $opts[$k] };" ^
  "foreach ($k in $opts.Keys) { if ((SetOptionProcess $k) -cne $opts[$k]) { throw ('RustDesk installe. Verification impossible pour '+$k+'. Verifier les parametres avant utilisation.') } };" ^
  "Write-Host 'RustDesk configure. Verifier le statut en ligne dans RustDesk.' -ForegroundColor Green" ^
  "} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
if defined ASGARX_PROBE exit /b %errorlevel%
if errorlevel 1 goto failed
if defined ASGARX_CHECK exit /b 0
pause
exit /b 0

:failed
if defined ASGARX_PROBE exit /b 1
if defined ASGARX_CHECK exit /b 1
echo Asgarx v%ASGARX_VERSION% - Installation interrompue ou configuration non verifiee.
pause
exit /b 1
