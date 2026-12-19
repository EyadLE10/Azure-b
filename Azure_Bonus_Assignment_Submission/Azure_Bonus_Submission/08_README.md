# Spin the Wheel

This shared demo stores a single wheel and timestamped history. Use synthetic entries only. Anyone who can reach the service can edit or clear them. Import UTF-8 CSV or plain text with one choice per line. Keep up to 16 unique names of 24 characters each. The browser shows the latest 100 results. CSV includes all rows in UTC.

## Local run

Use Docker Engine with Linux containers. From this directory run the following commands with a new named volume.

~~~sh
docker build -t spin-bonus .
docker volume create wheel-lab
docker run --rm -u 0 -v wheel-lab:/data spin-bonus sh -c "touch /data/.wheel-volume && chown 10001 /data"
docker run -d --name wheel-lab -p 127.0.0.1:18761:8000 -v wheel-lab:/data spin-bonus
~~~

Open http://127.0.0.1:18761. For development with Python 3.13 install Flask 3.1.2, set LOCAL_DATA to an existing writable test folder and run python -m flask --app app run. Never set this override in deployment.

## Browser verification

Use Python 3.13 with Playwright 1.66.1 and Edge. Run python tests/browser.py http://127.0.0.1:18761 on a fresh test database from the source directory. This modifies demo records. The pointer check derives the winning index from the browser's final rotation matrix. See evidence for local results. Stop the local demo using docker stop wheel-lab.

## VM preparation

These scripts target the Ubuntu SCSI layout used in Belgium Central. Confirm a new blank 4 GiB disk by name and LUN 0 in Azure and inspect lsblk before invoking disk.sh with its explicit initialization argument. It creates ext4 and records the UUID in fstab. Never run initialization on a restored volume. Run sudo bash scripts/deploy.sh with Docker Compose v2 installed. Compose binds the mounted filesystem to /data and maps host TCP 80 to Gunicorn on 8000. A missing marker prevents startup. The HTTP endpoint is for temporary demonstrations only.

## Reproducing the Azure run

The deployed VM was deallocated after testing. The captured IP is historical. Do not use an existing resource group. All commands below assume a fresh, authorized student subscription, the same allowed region and quota, and a cost review. The group creation script refuses an existing group.

Use PowerShell 7.4+, Azure CLI 2.94.1, OpenSSH, Python 3.13 and Edge. The host ran Ubuntu 24.04.5, Docker 29.1.3 and Compose 2.40.3. The Dockerfile pins Flask 3.1.2 and Gunicorn 23.0.0. For tests install Flask and Playwright 1.66.1. Install requests for the optional retail price query.

From 04_Source_Code, create evidence/ and run python tests/unit.py. For cloud work keep the same shell so the generated storage account name is preserved. Store all local keys under ignored work/ and keep them out of submissions. Verify the SSH fingerprint via a trusted Azure channel before accepting.

~~~powershell
az login
az account show --query "{Plan:name,State:state}"
. ./scripts/settings.ps1
ssh-keygen -t ed25519 -f work/wheelkey
. ./scripts/network.ps1
. ./scripts/storage.ps1
. ./scripts/vm.ps1
$ip=az network public-ip show -g $g -n pip-spin-wheel --query ipAddress -o tsv
az vm show -g $g -n $v --query storageProfile.dataDisks
Invoke-WheelHost "lsblk -f; ls -l /dev/disk/azure/scsi1"
~~~

Proceed only if LUN 0 is the new unformatted 4 GiB data disk. Check that the network rule matches the current admin address. The disk initialization command is one-time only.

~~~powershell
tar -cf work/app.tar app.py static Dockerfile docker-compose.yml .dockerignore scripts/disk.sh scripts/deploy.sh scripts/identity.py
scp -o UserKnownHostsFile=work/hosts -i work/wheelkey work/app.tar "wheeladmin@${ip}:"
Invoke-WheelHost 'tar xf app.tar; sed -i "s/\r$//" scripts/*.sh; sudo apt-get update && sudo apt-get install -y docker.io docker-compose-v2 sqlite3'
Invoke-WheelHost 'sudo bash scripts/disk.sh new-disk-spin-wheel-data-lun0-4GiB'
Invoke-WheelHost 'sudo bash scripts/deploy.sh'
python tests/browser.py "http://$ip"
. ./scripts/recover.ps1
. ./scripts/rbac.ps1
~~~

The recovery script interrupts the demo, unmounts the disk during snapshotting, remounts it and checks a separate clone. Run once with no concurrent writers. The account operator requires key lookup for CLI administrative transfer and delegation-key generation plus read access for the user SAS. Only if data read access is missing, repeat the narrow user assignment used in this run.

~~~powershell
$me=az ad signed-in-user show --query id -o tsv
az role assignment create --assignee-object-id $me --assignee-principal-type User --role "Storage Blob Data Reader" --scope $container -o none
~~~

Allow RBAC propagation. Execute blob.ps1 once on a new container. Do not enable debug logging or print token variables. The test expects matching hashes, anonymous denial, 200 and then 403. Verify the identity script returns 200 for GET and 403 for PUT.

~~~powershell
. ./scripts/blob.ps1
Invoke-WheelHost "python3 scripts/identity.py $sa"
. ./scripts/audit.ps1
az vm deallocate -g $g -n $v
az vm show -d -g $g -n $v --query powerState
~~~

## Evidence and limitations

05 contains two direct Edge captures and fifteen browser screenshots of saved command output or extracts, with typography adjusted for legibility. The Azure_Portal subfolder contains 16 additional screenshots from the signed-in Azure portal after VM deallocation. Browser chrome was cropped and sensitive fields masked. The command captures are browser views of the saved logs. The administrator IP was masked. 06 contains raw test records, CSV, original browser recording, network audit and resource state. 07 is a narrated edit using synthetic English speech. 10 contains editable documents. The operator observed an unsupported auto-shutdown schedule in Belgium Central and performed manual deallocation instead. Keep this lab isolated from production. Shared HTTP state is intentionally mutable and lacks per-user authentication.

## Cleanup

The audited group contains ten tagged resources. Deallocation stops compute billing only. Review 06_Test_Evidence/audit.txt and obtain explicit deletion permission. The cleanup script targets only this original group, verifies names and tags and prompts before deletion. It was not executed. Reproductions must review their own inventory and unique storage account. Recheck costs immediately after cleanup.

