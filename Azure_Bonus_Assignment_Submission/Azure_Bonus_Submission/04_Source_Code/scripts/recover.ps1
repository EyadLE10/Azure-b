function Get-WheelState { (Invoke-WebRequest "http://$ip/state").Content.Trim() }
$before=Get-WheelState
"Before $before"
foreach($action in 'restart','up -d --force-recreate --wait'){
 Invoke-WheelHost "sudo docker compose $action && sleep 3 && sudo docker compose ps -q"
 $after=Get-WheelState
 if($after -cne $before){throw 'State mismatch'}
 "$(Get-Date -Format o) $action PASS $after"
}
$verify='sudo sha256sum wheel.db; sudo sqlite3 -readonly wheel.db "select items from wheel; select * from history; pragma integrity_check;"'
Invoke-WheelHost 'sudo docker compose stop && sudo sync'
try{
 $original=Invoke-WheelHost "sudo bash -c 'cd /mnt/wheel-data && $verify'"
 $original
 Invoke-WheelHost 'sudo sync && sudo umount /mnt/wheel-data'
 az snapshot create -g $g -n snapshot-spin-wheel-data --source disk-spin-wheel-data --sku Standard_LRS --tags $tags --query provisioningState -o tsv
}finally{
 Invoke-WheelHost 'mountpoint -q /mnt/wheel-data || sudo mount /mnt/wheel-data; sudo bash scripts/deploy.sh >/dev/null 2>&1'
}
$snap=az snapshot show -g $g -n snapshot-spin-wheel-data --query id -o tsv
az disk create -g $g -n disk-spin-wheel-restored --source $snap --sku StandardSSD_LRS --tags $tags --query provisioningState -o tsv
az vm disk attach -g $g --vm-name $v -n disk-spin-wheel-restored --lun 1 -o none
Invoke-WheelHost 'sudo udevadm settle; ls -l /dev/disk/azure/scsi1/; lsblk -o NAME,SIZE,UUID,MOUNTPOINT; sudo mkdir -p /mnt/wheel-restore; sudo mount -o ro,noload /dev/disk/azure/scsi1/lun1 /mnt/wheel-restore && findmnt --mountpoint /mnt/wheel-restore'
try{
 $copy=Invoke-WheelHost "sudo bash -c 'cd /mnt/wheel-restore && $verify'"
 $copy
 if(Compare-Object $original $copy){throw 'Mismatch'}
 "$(Get-Date -Format o) SHA256, records and integrity PASS"
}finally{
 Invoke-WheelHost 'sudo umount /mnt/wheel-restore'
 az vm disk detach -g $g --vm-name $v -n disk-spin-wheel-restored -o none
}

