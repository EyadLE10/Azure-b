Invoke-WebRequest "http://$ip/export" -OutFile work/history.csv
$common=@('--account-name',$sa,'--container-name','wheel-exports','--name','history.csv','--only-show-errors')
az storage blob upload @common --auth-mode key -f work/history.csv -o none
az storage blob list --account-name $sa -c wheel-exports --auth-mode key --query "[].name" -o tsv
az storage blob download --overwrite true @common --auth-mode key -f work/retrieved.csv --no-progress -o none
$hash=(Get-FileHash work/history.csv).Hash
$retrieved=(Get-FileHash work/retrieved.csv).Hash
"Original $hash"; "Download $retrieved"
if($hash -ne $retrieved){throw 'Integrity failed'}
$url="https://$sa.blob.core.windows.net/wheel-exports/history.csv"
function Test-WheelUrl($label,$uri){
 $code=(Invoke-WebRequest -Uri $uri -SkipHttpErrorCheck).StatusCode
 "$(Get-Date -AsUTC -Format o) $label HTTP $code"
}
Test-WheelUrl anonymous $url
$expiry=[datetime]::UtcNow.AddMinutes(2).ToString('yyyy-MM-ddTHH:mm:ssZ')
$token=az storage blob generate-sas @common --auth-mode login --as-user --permissions r --https-only --expiry $expiry -o tsv
"Read-only HTTPS delegation expiry $expiry"
Test-WheelUrl valid "${url}?$token"
Start-Sleep -Seconds 130
Test-WheelUrl expired "${url}?$token"


