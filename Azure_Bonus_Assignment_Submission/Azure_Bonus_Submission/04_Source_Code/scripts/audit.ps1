az account show --query "{Plan:name,Status:state}" -o table
az group show -n $g --query "{Group:name,Region:location,State:properties.provisioningState}" -o table
az vm show -d -g $g -n $v --query "{VM:name,Size:hardwareProfile.vmSize,Image:storageProfile.imageReference.sku,Region:location,IP:publicIps,Identity:identity.type,State:powerState}" -o table
az network vnet show -g $g -n vnet-spin-wheel --query "{VNet:name,CIDR:addressSpace.addressPrefixes[0]}" -o table
az network vnet subnet list -g $g --vnet-name vnet-spin-wheel --query "[].{Subnet:name,Prefix:addressPrefix,Outbound:defaultOutboundAccess}" -o table
az network nic list-effective-nsg -g $g -n nic-spin-wheel --query "value[0].effectiveSecurityRules[].{Rule:name,Order:priority,Direction:direction,Source:sourceAddressPrefix,Port:destinationPortRange,Access:access}" -o table | ForEach-Object {$_ -replace '\d+\.\d+\.\d+\.\d+/32','ADMIN-IP/32'}
az vm show -g $g -n $v --query "storageProfile.dataDisks[].{Disk:name,LUN:lun}" -o table
az disk list -g $g --query "[].{Disk:name,GiB:diskSizeGB,SKU:sku.name,Status:diskState}" -o table
az snapshot list -g $g --query "[].{Snapshot:name,GiB:diskSizeGB,Status:provisioningState}" -o table
az storage account show -g $g -n $sa --query "{Account:name,SKU:sku.name,TLS:minimumTlsVersion,HTTPS:enableHttpsTrafficOnly,Anonymous:allowBlobPublicAccess}" -o table
az storage container-rm show -g $g --storage-account $sa -n wheel-exports --query "{Container:name,Access:publicAccess}" -o table
$scope=(az storage account show -g $g -n $sa --query id -o tsv)+'/blobServices/default/containers/wheel-exports'
az role assignment list --scope $scope --query "[].{Role:roleDefinitionName,Principal:principalType}" -o table
az resource list -g $g --query "[].{Resource:name,Kind:type,Project:tags.Project}" -o table

