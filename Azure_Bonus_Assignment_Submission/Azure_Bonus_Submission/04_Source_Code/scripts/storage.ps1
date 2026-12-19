az storage account create -g $g -n $sa -l $l --sku Standard_LRS --kind StorageV2 --https-only true --min-tls-version TLS1_2 --allow-blob-public-access false --tags $tags --only-show-errors -o none
az storage container-rm create -g $g --storage-account $sa -n wheel-exports --public-access off -o none
