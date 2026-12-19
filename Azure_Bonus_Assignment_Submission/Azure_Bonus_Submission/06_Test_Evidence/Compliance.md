# Assessment evidence

| Assessment criterion | Marks | Status | Supporting evidence |
|---|---:|---|---|
| Virtual Machine and Docker Deployment | 1 | PASS | audit.txt, host.txt, build.txt, Edge_Azure.webm |
| Networking and Security | 1 | PASS | audit.txt, nsg.txt, browser.txt |
| Storage, Persistence and Recovery | 1 | PASS | mount.txt, recovery.txt, blob-final.txt, history.csv |
| RBAC and Azure CLI | 1 | PASS | audit.txt, identity.txt, 03_Azure_CLI_Commands.md |
| Comparative Analysis and Documentation | 1 | PASS | report pp. 5–6, reference links, diagram, video |

These are implementation checks, not an awarded grade. The evidence below is grouped where a single output answers several requirements. See checks.csv for the individual test record.

| Requirement | Status | Result and evidence |
|---|---|---|
| Student subscription, group, tags and inventory | PASS | audit.txt and tags.txt show enabled student plan and ten resources |
| VM name, public IP, OS, SKU, region and identity | PASS | compute.png and host.txt |
| Public and private subnets, default outbound | PASS | network.png shows both /24s and False |
| Effective rules, SSH restriction, default rules | PASS | nsg.png and nsg.txt, masked /32 |
| Docker build, non-root, health, bind and restart configuration | PASS | build.txt, host.txt, Dockerfile and Compose |
| Browser access, choices, edit, deletion, import, animation, history and export | PASS | Edge_Azure.webm, result.png, mobile.png, browser.txt |
| Clear, confirmation paths and reset | PASS | static/ui.js contains both confirmations. unit.txt covers backend clear and reset. Dialog clicks were not separately recorded. |
| Disk attachment, ext4 mount and database | PASS | mount.txt, host.txt, audit.txt |
| Original and recreated data | PASS | persistence.png and recovery.txt compare state and IDs |
| Snapshot and restored disk | PASS | disks.png, original.png, clone.png, restored.png and recovery.txt |
| Secure storage, private container, upload and retrieval | PASS | storage.png, blob-final.txt and history.csv |
| Anonymous refusal, successful SAS and expiry | PASS | blob.png shows 409, 200 and 403 |
| Managed identity role and negative test | PASS | audit.txt and identity.png |
| CLI and AWS comparison | PASS | 03 command table, report and references |
| 4–6 page report and editable architecture | PASS | PDF, PNG and 10_Editable |
| Recorded demonstration | PASS | H.264 MP4, 1920 × 1080, English synthetic narration |
| Azure Portal screenshots | PASS | Azure_Portal includes 16 redacted images covering subscription, group, VM, disks, identity, network rules, subnets, snapshot, storage, CSV and RBAC. |
| Scheduled shutdown | BLOCKED | Regional schedule service unavailable. Manual deallocation verified in stopped.txt. |
| Cleanup scope and cost | PASS | tags.txt, audit.txt, prices.txt and cleanup.ps1. Permanent deletion awaits approval. |

The 26 Azure checks count the two spins separately. Earlier failures were investigated and the corrected tests rerun. The 24 local checks are separate. Unit results were obtained with the local Python test environment. The initial failed SAS attempt is retained for comparison.

