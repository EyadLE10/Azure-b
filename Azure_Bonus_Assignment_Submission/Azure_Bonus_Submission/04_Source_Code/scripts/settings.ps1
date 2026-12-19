$ErrorActionPreference='Stop'
$PSNativeCommandUseErrorActionPreference=$true
$g='rg-spin-wheel-bonus'
$l='belgiumcentral'
$v='vm-spin-wheel'
$tags='Project=AzureBonusAssignment','Application=SpinTheWheel','Environment=Education'
if(!(Test-Path work)){New-Item -ItemType Directory work | Out-Null}
$sa='wheel'+[guid]::NewGuid().ToString('N').Substring(0,14)
function Invoke-WheelHost([string]$command){
 ssh -o UserKnownHostsFile=work/hosts -i work/wheelkey "wheeladmin@$ip" $command
}
