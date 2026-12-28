$env:APPDATA = Join-Path $env:CASE_DIR 'user'
$env:windir = Join-Path $env:CASE_DIR 'windows'
$script:poll = 0
function Throw-NoNetwork { throw 'Unexpected download in simulation' }
function Throw-NoInstall { throw 'Unexpected installation in simulation' }
function Start-Sleep { param($Seconds,$Milliseconds) }
function Get-AuthenticodeSignature {
    param($LiteralPath)
    if ($LiteralPath -ne (Join-Path $env:TEST_HOME 'Fixture.exe')) { throw 'Unexpected file' }
    $cert = [pscustomobject]@{}
    $cert | Add-Member ScriptMethod GetNameInfo { 'Purslane' }
    $status = if ($env:CASE_NAME -eq 'untrusted') { 'NotSigned' } else { 'Valid' }
    return [pscustomobject]@{Status=$status;SignerCertificate=$cert}
}
function Get-CimInstance {
    param($ClassName,$Filter)
    if ($ClassName -eq 'Win32_Service') {
        $script:poll++
        if ($script:poll -le 3) { return [pscustomobject]@{State='Running';PathName='stub --import-config temp'} }
        return [pscustomobject]@{State='Running';PathName='stub --service'}
    }
    if ($script:poll -le 3) { throw 'Transient service used' }
    if ($env:CASE_NAME -eq 'noHost' -or $script:poll -eq 4) { return }
    if ($script:poll -gt 5) { Set-Content (Join-Path $env:CASE_DIR 'ready') 'ready' }
    return [pscustomobject]@{ExecutablePath=$exe;ProcessId=7;CommandLine='stub --server'}
}
