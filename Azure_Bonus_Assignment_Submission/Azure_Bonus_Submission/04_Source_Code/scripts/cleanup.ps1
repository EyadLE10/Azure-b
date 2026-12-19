$ErrorActionPreference='Stop'
$PSNativeCommandUseErrorActionPreference=$true
$g='rg-spin-wheel-bonus'
$group=az group show -n $g -o json | ConvertFrom-Json
if($group.tags.Project -ne 'AzureBonusAssignment' -or $group.tags.Application -ne 'SpinTheWheel'){throw 'Group mismatch'}
$expected=@('vnet-spin-wheel','nsg-spin-wheel','pip-spin-wheel','nic-spin-wheel','vm-spin-wheel','disk-spin-wheel-os','disk-spin-wheel-data','disk-spin-wheel-restored','snapshot-spin-wheel-data','wheeleea9be9106c54e')
$resources=az resource list -g $g -o json | ConvertFrom-Json
$resources | Select-Object name,type,location
if($resources.Count -ne 10 -or (Compare-Object $expected $resources.name)){throw 'Unexpected inventory'}
foreach($r in $resources){if($r.tags.Project -ne 'AzureBonusAssignment' -or $r.tags.Application -ne 'SpinTheWheel' -or $r.tags.Environment -ne 'Education'){throw 'Unexpected tags'}}
Write-Host 'Inventory verified. Run deletion only with explicit authorization from the account holder.'
if((Read-Host 'Enter DELETE rg-spin-wheel-bonus to request permanent removal') -ceq 'DELETE rg-spin-wheel-bonus'){
 az group delete --name $g --subscription ($group.id.Split('/')[2])
}
