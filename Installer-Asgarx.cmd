@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "ASGARX_VERSION=1.0.3"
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
echo Installation ou reparation du service RustDesk et mises a jour automatiques.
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
  "$exe=Join-Path $env:ProgramFiles 'RustDesk\RustDesk.exe';" ^
  "if (-not $env:ASGARX_PROBE) {" ^
  "if (Test-Path -LiteralPath $exe -PathType Leaf) { Write-Host '[2/4] RustDesk detecte. Reparation sans reinstallation.'; exit 0 };" ^
  "if ((Get-Service RustDesk -ErrorAction SilentlyContinue) -or (Get-Process RustDesk -ErrorAction SilentlyContinue)) { throw 'Autre installation ou client portable detecte. Verifier son emplacement.' }" ^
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
  "Write-Host 'Signature valide. Installation en cours...';" ^
  "$p=Start-Process -FilePath $file -ArgumentList '--silent-install' -PassThru; if (-not $p.WaitForExit(180000)) { throw 'Installation encore en cours apres 3 minutes. Verifier RustDesk.' };" ^
  "if ($p.ExitCode -ne 0) { throw 'Echec de l installation.' }" ^
  "} finally { Remove-Item -LiteralPath $dir.FullName -Recurse -Force };" ^
  "exit 0" ^
  "} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
if defined ASGARX_PROBE exit /b %errorlevel%
if errorlevel 1 goto failed
if defined ASGARX_CHECK exit /b 0

rem Configuration
"%PS%" -NoProfile -Command ^
  "$ErrorActionPreference='Stop'; try {" ^
  "$exe=Join-Path $env:ProgramFiles 'RustDesk\RustDesk.exe';" ^
  "$server='support.srv1.asgarx.com';" ^
  "$opts=[ordered]@{'approve-mode'='click';'key'='kDLZ+kRe2YK7MqtE2M2fBzUwg3qkUANjtdNp20S8w9o=';'api-server'='https://'+$server;'relay-server'=$server;'custom-rendezvous-server'=$server;'allow-websocket'='Y';'allow-auto-update'='Y'};" ^
  "$network=@('custom-rendezvous-server','relay-server','api-server','key');" ^
  "function Wait-HostReady {" ^
  "$last=0;" ^
  "for ($i=0; $i -lt 60; $i++) {" ^
  "$s=Get-CimInstance Win32_Service -Filter 'Name = ''RustDesk''';" ^
  "if ($s.State -eq 'Running' -and $s.PathName -match '\s--service(\s|$)') {" ^
  "$workers=Get-CimInstance Win32_Process -Filter 'Name = ''rustdesk.exe''';" ^
  "$worker=$workers | Where-Object { $_.ExecutablePath -eq $exe -and $_.CommandLine -match '\s--server(\s|$)' } | Select-Object -First 1;" ^
  "if ($worker.ProcessId -and $last -eq $worker.ProcessId) { return };" ^
  "$last=$worker.ProcessId;" ^
  "} else { $last=0 };" ^
  "Start-Sleep -Seconds 2;" ^
  "};" ^
  "throw 'Service RustDesk ou processus --server indisponible. Verifier le service Windows RustDesk.';" ^
  "};" ^
  "function Invoke-Client([string]$line) {" ^
  "$info=New-Object System.Diagnostics.ProcessStartInfo;" ^
  "$info.FileName=$exe; $info.WorkingDirectory=Split-Path $exe; $info.Arguments=$line;" ^
  "$info.UseShellExecute=$false; $info.RedirectStandardOutput=$true;" ^
  "$proc=[Diagnostics.Process]::Start($info);" ^
  "try {" ^
  "if (-not $proc.WaitForExit(15000) -or $proc.ExitCode -ne 0) { throw 'Commande RustDesk en echec ou trop longue.' };" ^
  "$reply=$proc.StandardOutput.ReadToEnd().Trim();" ^
  "if ($reply -match 'administrative privileges required|Settings are disabled') { throw 'RustDesk refuse la modification des parametres.' };" ^
  "return $reply;" ^
  "} finally { $proc.Dispose() }" ^
  "};" ^
  "function Read-Settings([string]$root) {" ^
  "$path=Join-Path $root 'RustDesk\config\RustDesk2.toml';" ^
  "$data=@{}; $inside=$false;" ^
  "if (Test-Path -LiteralPath $path -PathType Leaf) {" ^
  "foreach ($line in [IO.File]::ReadLines($path)) {" ^
  "if ($line -match '^\s*\[') { $inside=$line -match '^\s*\[options\]\s*$' };" ^
  "if ($inside -and $line -match '^\s*[\x22\x27]?([a-zA-Z0-9_-]+)[\x22\x27]?\s*=\s*[\x22\x27]([^\x22\x27]*)[\x22\x27]\s*$' -and $opts.Contains($Matches[1])) { $data[$Matches[1]]=$Matches[2] }" ^
  "}" ^
  "};" ^
  "return $data;" ^
  "};" ^
  "function Read-ServiceSettings {" ^
  "$base=Join-Path $env:windir 'ServiceProfiles\LocalService\AppData\Roaming';" ^
  "if (-not (Test-Path -LiteralPath (Join-Path $base 'RustDesk\config\RustDesk2.toml'))) { $base=Join-Path $env:windir 'System32\config\systemprofile\AppData\Roaming' };" ^
  "return Read-Settings $base;" ^
  "};" ^
  "function Check-Target($map) {" ^
  "foreach ($k in $network) { if ($map[$k] -and $map[$k] -cne $opts[$k]) { throw ('Configuration differente detectee pour '+$k+'. Profil conserve.') } }" ^
  "};" ^
  "Write-Host '[3/4] Attente du service et du moteur RustDesk...';" ^
  "Wait-HostReady;" ^
  "$sig=Get-AuthenticodeSignature -LiteralPath $exe;" ^
  "if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.GetNameInfo('SimpleName',$false) -cne 'Purslane') { throw 'Signature de RustDesk installe non reconnue.' };" ^
  "$v=Invoke-Client '--version';" ^
  "if ($v -notmatch '^\d+\.\d+\.\d+$' -or [version]$v -lt [version]'1.5.5') { throw 'Version installee non prise en charge. RustDesk 1.5.5 minimum.' };" ^
  "Write-Host '[4/4] Configuration de RustDesk' $v 'pour' $server;" ^
  "Check-Target (Read-ServiceSettings); Check-Target (Read-Settings $env:APPDATA);" ^
  "for ($attempt=1; $attempt -le 3; $attempt++) {" ^
  "$state=@{};" ^
  "foreach ($k in $opts.Keys) { $state[$k]=Invoke-Client ('--option '+$k) };" ^
  "Check-Target $state;" ^
  "$disk=Read-ServiceSettings; Check-Target $disk; $userDisk=Read-Settings $env:APPDATA; Check-Target $userDisk;" ^
  "foreach ($k in $opts.Keys) {" ^
  "if ($state[$k] -cne $opts[$k] -or $disk[$k] -cne $opts[$k] -or $userDisk[$k] -cne $opts[$k]) {" ^
  "Write-Host 'Application de' $k;" ^
  "$null=Invoke-Client ('--option '+$k+' '+$opts[$k]);" ^
  "Start-Sleep -Milliseconds 400;" ^
  "}" ^
  "};" ^
  "Wait-HostReady;" ^
  "$bad=@();" ^
  "foreach ($k in $opts.Keys) { if ((Invoke-Client ('--option '+$k)) -cne $opts[$k]) { $bad+='client/'+$k } };" ^
  "$disk=Read-ServiceSettings; $userDisk=Read-Settings $env:APPDATA;" ^
  "foreach ($k in $opts.Keys) {" ^
  "if ($disk[$k] -cne $opts[$k]) { $bad+='service/'+$k };" ^
  "if ($userDisk[$k] -cne $opts[$k]) { $bad+='profil/'+$k }" ^
  "};" ^
  "if ($bad.Count -eq 0) { break };" ^
  "Write-Host 'Verification' $attempt ':' ($bad -join ', ');" ^
  "Start-Sleep -Seconds 2;" ^
  "};" ^
  "if ($bad.Count) { throw 'Configuration incomplete. Voir les options signalees ci-dessus.' };" ^
  "Write-Host '7 reglages verifies dans RustDesk et les deux profils. Rouvrir les parametres reseau.' -ForegroundColor Green;" ^
  "exit 0" ^
  "} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }"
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
