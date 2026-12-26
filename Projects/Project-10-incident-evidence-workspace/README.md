# Project 10: Cloud Incident Evidence Collection and Response Workspace

**Course:** Cloud Computing, BSE-V

| Member | Roll number |
|---|---|
| Ayesha Afifa | FA24B1-SE-001 |
| Ayesha Maqsood | FA24B1-SE-042 |
| Areeba Habib | FA24B1-SE-011 |

## Overview
A defensive incident-response lab. Two Nginx application hosts and one collector run on AWS (ap-southeast-1). Terraform builds the lab, Ansible configures it, and Bash scripts collect timestamped evidence protected by SHA-256 manifests. A restricted portal shows a sanitized summary.

## Architecture
```mermaid
flowchart LR
  admin["Administrator: Codespace and laptop (/32)"]
  subgraph vpc["VPC 10.10.0.0/16, public subnet 10.10.1.0/24"]
    app1["case-2026-001-app1 (app-sg)"]
    app2["case-2026-001-app2 (app-sg)"]
    col["case-2026-001-collector (collector-sg)"]
  end
  admin -->|"SSH 22, HTTP 80: Ansible and tests"| app1
  admin -->|"SSH 22, HTTP 80"| app2
  admin -->|"SSH 22, portal HTTP 80"| col
  col -.->|"HTTP 80 allowed"| app1
  col -.->|"HTTP 80 allowed"| app2
```
Evidence path: application host → fetched to the Ansible controller (Codespace) → copied to the collector.

| Tool | Responsibility |
|---|---|
| Terraform | VPC, subnet, routing, security groups, key pair, EC2 instances, tags |
| Ansible | Nginx, UFW, protected directories, portal, collection, drill, remediation |
| Bash | Read-only evidence collection and SHA-256 manifest |

## Directories
| Directory | Purpose |
|---|---|
| terraform/ | Root configuration and the network and instances modules |
| ansible/ | Inventory, roles (app, collector) and playbooks |
| scripts/ | Collection, manifest, case record and playbook runner |
| evidence/ | Raw bundles, never committed |
| reports/ | Sanitized incident summary |
| screenshots/ | Submission screenshots |
| docs/ | Incident runbook and case notes |
| report/ | Final PDF report |

## Prerequisites
AWS lab account, AWS CLI, Terraform 1.5 or newer, Python 3 with venv, GitHub CLI and curl.

## Deployment sequence
Run from the project directory.
```bash
ssh-keygen -t ed25519 -N "" -f ~/.ssh/project10
cp terraform/terraform.tfvars.example terraform/terraform.tfvars   # then edit the values
python3 -m venv ~/.p10-venv && ~/.p10-venv/bin/pip install ansible boto3
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=p10.tfplan
terraform -chdir=terraform apply p10.tfplan
bash scripts/record-case.sh
bash scripts/run.sh site
bash scripts/run.sh collect -e phase=baseline
```

## Terraform
- **Variables:** case_id, admin_cidrs, owner (required); aws_region, environment, vpc_cidr, subnet_cidr, instance_type, public_key_path (defaults). case_id and admin_cidrs are validated.
- **Modules:** `network` (VPC, subnet, internet gateway, route table, security groups) and `instances` (key pair and three instances from a role map).
- **Outputs:** vpc_id, and servers (instance ID, role, public and private IP).
- **State:** local state in terraform/, excluded from Git. The provider lock file is committed.

## Ansible and Bash
- **Inventory:** `amazon.aws.aws_ec2`, filtered by the Project tag and grouped as role_app and role_collector.
- **Playbooks:** site, collect, simulate, remediate, verify.
- **Scripts:** collect-local.sh, build-manifest.sh, record-case.sh, run.sh.

## Verification
| Test | Result |
|---|---|
| Baseline collection | Nginx active on both hosts, manifests verified |
| Incident (Nginx stopped on app1) | Summary shows app1 inactive and port 80 missing |
| Remediation | Only app1 changed; HTTP answers again |
| Post-remediation collection | New bundle, earlier bundles preserved and verified |
| Raw evidence over HTTP | 404 Not Found |

Screenshots are in [screenshots/](screenshots/).

## Security decisions
- SSH and the portal accept only administrator /32 addresses.
- IMDSv2 is required and root volumes are encrypted.
- Evidence directories are root:evidence and not world-readable; the web root holds only the summary.
- The portal shows counts and states, never raw log lines.
- Keys, state, real tfvars and raw evidence are excluded from Git.

## Known limitations
- The portal uses HTTP, not HTTPS.
- All hosts are in one public subnet in one Availability Zone.
- Manifests are not digitally signed, so a root user on the collector could replace both files and hashes.
- Terraform state is local, and the administrator IP can change between sessions.

## Troubleshooting
| Problem | Check |
|---|---|
| Inventory is empty | AWS credentials, region and the Project tag |
| SSH or portal unreachable | Current public IP against admin_cidrs, then apply again |
| Ansible ignores ansible.cfg | Use scripts/run.sh, which sets ANSIBLE_CONFIG |
| Nginx does not start | Run `sudo nginx -t` on the host |

## Recovery
`bash scripts/run.sh remediate` restores Nginx after a bundle has been preserved. To rebuild the lab, destroy it and repeat the deployment sequence.

## Cost control and cleanup
Destroy the lab as soon as the evidence is captured. Bundles on the collector are removed with it.
```bash
terraform -chdir=terraform destroy
aws ec2 describe-instances --region ap-southeast-1 --filters Name=tag:Project,Values=Project-10 Name=instance-state-name,Values=pending,running,stopping,stopped --query 'Reservations[].Instances[].InstanceId'
```
Also check volumes, security groups, VPCs and key pairs with the same tag. The project creates no S3 resources.
