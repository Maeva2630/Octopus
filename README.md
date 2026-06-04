# Octopus Project

### Description

This project automates the **multi-tier deployment** of a voting application onto 5 distinct bare-metal/virtual machines running Debian 13, without using any containerization technology (Docker, Podman, etc.). The entire infrastructure is ran efficiently, securely using Ansible.

---

## Architecture Overview

The application components are distributed across 5 dedicated instances, communicating over the network using environment variables (12-Factor App methodology):

  ![alt text](layout.png)

<br>

## Security & Vault Configuration

Security is primary. **Zero clear-text passwords** are stored in this repository.
The sensitive database password `(democracyIsFragile)` is encrypted inside `group_vars/all.yml` using **Ansible Vault**.

To view or edit the encrypted variables, you must use the vault password file:
`ansible-vault edit group_vars/all.yml --vault-password-file /tmp/.vault_pass`

<br>

## Local Development & Simulation (QEMU/KVM)

To test the Ansible playbook locally before executing it on the production infrastructure, a local virtualized environment can be spun up using QEMU and KVM.

A helper script named `start_vms.sh` is provided to automate the provisioning of 5 lightweight Debian 13 virtual machines on your local host.

| VM Hostname | Local SSH Port | Port Forwarding / Notes |
|:------------|:---------------|:------------------------|
| `redis-1`   | `2221`         | Forwards host `6379` to guest `6379` |
| `postgresql-1`| `2222`       | Forwards host `5432` to guest `5432` |
| `poll-1`    | `2223`         | Forwards host `5000` to guest `80` (HTTP) |
| `worker-1`  | `2224`         | No public ports exposed |
| `result-1`  | `2225`         | Forwards host `4000` to guest `80` (HTTP) |

<br>

### How to use the Local Environment

1. **Start the virtual machines:**
   Ensure your `.qcow2` Debian 13 base images are placed inside `~/octopus_vms/`, make the script executable, and run it:

   ```
   chmod +x start_vms.sh
   ./start_vms.sh
   ```
   Note: The script uses KVM hardware acceleration (`-enable-kvm`) and runs the VMs silently in the background (`-daemonize`).

<br>

2. **Configure your Local Inventory:**

To point Ansible to these QEMU instances, make sure your local testing inventory file (e.g., `local_development`) targets the forwarded SSH ports:

```
[redis]
redis-1 ansible_host=127.0.0.1 ansible_port=2221

[postgresql]
postgresql-1 ansible_host=127.0.0.1 ansible_port=2222

[poll]
poll-1 ansible_host=127.0.0.1 ansible_port=2223

[worker]
worker-1 ansible_host=127.0.0.1 ansible_port=2224

[result]
result-1 ansible_host=127.0.0.1 ansible_port=2225
```

<br>

## Deployment Guide

#### Prerequisites

- 5 virtual machines running Debian 13.
- SSH access to all machines configured for a non-root user with passwordless `sudo` privileges.
- A `production` inventory file mapping the target IPs to the required host groups.

#### Production Inventory Structure Example

The production inventory file must look like this:

```
[redis]
redis-1 ansible_host=1.1.1.1

[postgresql]
postgresql-1 ansible_host=2.2.2.2

[poll]
poll-1 ansible_host=3.3.3.3

[worker]
worker-1 ansible_host=4.4.4.4

[result]
result-1 ansible_host=5.5.5.5
```

<br>

## Execution Commands

These commands are available in the script file `ansible_start.sh`.

```
# 1. Export the vault password file path
export ANSIBLE_VAULT_PASSWORD_FILE=/tmp/.vault_pass

# 2. Store the vault password
echo "verySecretPassword" > /tmp/.vault_pass

# 3. Execute the playbook against production
ansible-playbook -i production playbook.yml
```
