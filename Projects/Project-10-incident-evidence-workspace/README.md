# Project 10: Cloud Incident Evidence Collection and Response Workspace

Defensive lab with two Nginx application servers and one evidence collector.
AWS region: ap-southeast-1.

## Directories

| Directory | Purpose |
|---|---|
| terraform/ | AWS network and EC2 instances (modules: network, instances) |
| ansible/ | Roles (app, collector) and playbooks (collect, remediate) |
| scripts/ | Bash evidence collection and SHA-256 manifest |
| evidence/ | Generated evidence bundles (not committed) |
| reports/ | Generated, sanitized incident summaries |
| screenshots/ | Submission screenshots |
| docs/ | Incident runbook |
| report/ | Final PDF report |
