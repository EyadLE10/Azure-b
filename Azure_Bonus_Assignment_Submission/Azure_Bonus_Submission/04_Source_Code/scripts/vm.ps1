az vm create -g $g -n $v --nics nic-spin-wheel --image Ubuntu2404 --size Standard_B2ats_v2 --admin-username wheeladmin --authentication-type ssh --ssh-key-values work/wheelkey.pub --storage-sku StandardSSD_LRS --os-disk-name disk-spin-wheel-os --assign-identity --tags $tags --only-show-errors -o none
az disk create -g $g -n disk-spin-wheel-data --size-gb 4 --sku StandardSSD_LRS --tags $tags -o none
az vm disk attach -g $g --vm-name $v -n disk-spin-wheel-data --lun 0 -o none
