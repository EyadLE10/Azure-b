$scope=az storage account show -g $g -n $sa --query id -o tsv
$container="$scope/blobServices/default/containers/wheel-exports"
$principal=az vm show -g $g -n $v --query identity.principalId -o tsv
az role assignment create --assignee-object-id $principal --assignee-principal-type ServicePrincipal --role "Storage Blob Data Reader" --scope $container --query "{role:roleDefinitionName,type:principalType}" -o table
