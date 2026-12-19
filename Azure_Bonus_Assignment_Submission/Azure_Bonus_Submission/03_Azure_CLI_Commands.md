# Azure CLI operations

Run commands from 04_Source_Code using the variables and safeguards in 08_README.md. This table shows representative invocations. The named scripts include full arguments, tags and error handling. Account and principal identifiers are omitted. All resources were in Belgium Central. The group was absent before creation.

| Command or script operation | Purpose and observed result | AWS analogue |
|---|---|---|
| az account show --query "{Plan:name,State:state}" | Confirmed Azure for Students, Enabled. | sts get-caller-identity plus billing console |
| az policy assignment list | Found five allowed regions. | Organizations policies |
| az vm list-usage -l belgiumcentral | 6 regional vCPUs and 10 Basv2 family vCPUs available before creation. | Service Quotas |
| az vm list-skus -l germanywestcentral --size Standard_B1s --all | Location restriction led to checking alternatives. | ec2 describe-instance-type-offerings |
| az group create -n $g -l $l --tags $tags | Created rg-spin-wheel-bonus with three project tags. | Resource Groups and tagging, different deletion semantics |
| az network vnet create (network.ps1) | Created 10.10.0.0/16 and subnet-public on 10.10.1.0/24. | ec2 create-vpc and create-subnet |
| az network vnet subnet create (network.ps1) | Created subnet-private on 10.10.2.0/24 with default outbound disabled. | ec2 create-subnet |
| az network nsg rule create (network.ps1) | Applied 100 SSH /32, 110 HTTP, 120 deny. | authorize-security-group-ingress for allow rules |
| az network nic list-effective-nsg -g $g -n nic-spin-wheel | Confirmed rule order in nsg.txt. | describe-network-interfaces and describe-security-groups |
| az vm create (vm.ps1) | Created vm-spin-wheel with Ubuntu 24.04, managed identity and SSH key. | ec2 run-instances |
| az disk create -g $g -n disk-spin-wheel-data --size-gb 4 --sku StandardSSD_LRS | Provisioned a blank disk. | ec2 create-volume |
| az vm disk attach -g $g --vm-name $v -n disk-spin-wheel-data --lun 0 | Verified LUN 0 and /dev/sdb before initialization. | ec2 attach-volume |
| az snapshot create (recover.ps1) | Snapshot of unmounted data disk succeeded. | ec2 create-snapshot |
| az disk create -g $g -n disk-spin-wheel-restored --source $snap --sku StandardSSD_LRS | Created a clone. Comparison passed at LUN 1. | ec2 create-volume --snapshot-id |
| az vm disk detach -g $g --vm-name $v -n disk-spin-wheel-restored | Clone unattached after verification. | ec2 detach-volume |
| az storage account create (storage.ps1) | Standard_LRS, TLS 1.2, HTTPS only, anonymous access disabled. | S3 settings at account and bucket level |
| az storage container-rm create (storage.ps1) | wheel-exports, public access None. | s3api create-bucket |
| az storage blob upload and az storage blob list (blob.ps1) | Operator uploaded and listed history.csv. Initial operator login lacked data rights. CLI resolved the key internally for transfer. | s3 cp and s3 ls |
| az storage blob download (blob.ps1) | Download digest matched original. | s3 cp |
| az storage blob generate-sas @common --auth-mode login --as-user --permissions r --https-only --expiry $expiry | Captured in memory only. First test denied before the operator read grant. Fresh SAS returned 200 and then 403. | s3 presign |
| az role assignment create (rbac.ps1) | Container reader for the VM principal. A separate reader grant let the operator delegate reads. | IAM role policy on object prefix |
| az role assignment list --scope $scope | User and service principal both listed as readers at container scope. | IAM policy inspection |
| az resource list -g $g | Ten tagged resources. See audit.txt and tags.txt. | Resource Groups Tagging API |
| az vm auto-shutdown (three-hour safety target) | BLOCKED by LocationNotAvailableForResourceType for Microsoft.DevTestLab/schedules. | EventBridge Scheduler |
| az vm deallocate -g $g -n $v | VM deallocated, verified with az vm show -d. | ec2 stop-instances |

The first SAS was tested at 18:38 UTC and returned 403 while still valid. Its diagnostic output is preserved in blob-first.txt. The corrected run is blob-final.txt. The browser recording was captured before recovery. The timestamps for VM, HTTP and browser checks use UTC unless a local +02:00 offset appears.
