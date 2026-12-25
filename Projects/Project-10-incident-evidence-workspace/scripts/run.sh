#!/usr/bin/env bash
# Usage: bash scripts/run.sh <site|collect|simulate|remediate|verify> [ansible options]
set -euo pipefail
cd "$(dirname "$0")/../ansible"
source "$HOME/.p10-venv/bin/activate"
# Set explicitly: Ansible ignores ansible.cfg in world-writable directories
export ANSIBLE_CONFIG=$PWD/ansible.cfg
playbook=$1
shift
ansible-playbook "playbooks/$playbook.yml" "$@"
