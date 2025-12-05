# Ansible Automation Setup Summary

Complete Ansible automation for server provisioning and deployment of FriendlyBlog.

## What Was Created

### Directory Structure

```
ansible/
├── ansible.cfg                    # Ansible configuration
├── inventory/
│   └── hosts.yml                 # Server inventory and variables
├── playbooks/
│   ├── setup-server.yml          # Server provisioning playbook
│   └── deploy.yml                # Application deployment playbook
├── roles/
│   ├── common/                   # System basics (packages, swap, updates)
│   ├── security/                 # Firewall, fail2ban, SSH hardening
│   ├── docker/                   # Docker CE installation
│   ├── ruby/                     # Ruby 3.3.6 via rbenv
│   ├── postgresql-client/        # PostgreSQL client tools
│   └── nodejs/                   # Node.js 20.x and Yarn
└── README.md                     # Detailed Ansible documentation
```

## Key Features

### ✅ Complete Server Provisioning

The Ansible automation provides **fully automated server setup**:

1. **System Configuration**
   - Timezone setup (UTC)
   - 2GB swap file creation
   - System package updates
   - Essential build tools

2. **Security Hardening**
   - UFW firewall (ports 22, 80, 443)
   - fail2ban for brute-force protection
   - SSH hardening (no root login, no password auth)
   - Automatic security updates

3. **Development Stack**
   - Ruby 3.3.6 via rbenv
   - Bundler 2.5.0
   - Kamal gem
   - Node.js 20.x LTS
   - Yarn package manager
   - PostgreSQL 16 client tools

4. **Container Platform**
   - Docker CE (latest)
   - Docker Compose plugin
   - Configured logging and storage
   - Private network for Kamal

5. **Application Structure**
   - Directory structure creation
   - Persistent storage setup
   - Environment file template
   - Backup directory

### ✅ Automated Deployment

The deployment playbook handles:

- Git repository cloning/updating
- Environment variable management
- Kamal deployment execution
- Database setup (first time)
- Health verification

## Quick Start

### Prerequisites

```bash
# Install Ansible
brew install ansible           # macOS
# or
sudo apt install ansible       # Ubuntu/Debian

# Verify installation
ansible --version
```

### Usage

```bash
# 1. Provision server (first time - ~10-15 minutes)
make ansible-setup

# 2. Configure secrets on server
ssh pulgamecanica-serv-pt@evil-penguin.com
nano /home/pulgamecanica-serv-pt/friendly_dev_blog/shared/.env.production

# 3. Deploy application
make ansible-deploy

# 4. Setup database (if first time)
make db-setup

# 5. Verify
make status
make health
```

## Available Commands

### Ansible Operations

| Command | Description |
|---------|-------------|
| `make ansible-setup` | Full server provisioning (first time) |
| `make ansible-deploy` | Deploy/update application |
| `make ansible-ping` | Test connectivity to server |
| `make ansible-facts` | Gather server information |
| `make ansible-check` | Dry-run (see changes without applying) |
| `make ansible-logs` | View Ansible execution logs |

## Roles Breakdown

### 1. Common Role

**Purpose:** System basics and common packages

**Tasks:**
- Set timezone to UTC
- Install build tools (gcc, make, git, etc.)
- Install system utilities (curl, wget, vim, htop)
- Create 2GB swap file
- Configure swappiness (vm.swappiness=10)
- System updates

**Packages Installed:**
- build-essential, git, curl, wget, vim, htop
- libssl-dev, libreadline-dev, zlib1g-dev
- libpq-dev (PostgreSQL development libraries)
- And 20+ more essential packages

### 2. Security Role

**Purpose:** Harden server security

**Tasks:**
- Configure UFW firewall
- Install and configure fail2ban
- Disable root SSH login
- Disable password authentication
- Setup automatic security updates

**Firewall Rules:**
- Port 22: SSH (allowed)
- Port 80: HTTP (allowed)
- Port 443: HTTPS (allowed)
- Default: Deny incoming, allow outgoing

### 3. Docker Role

**Purpose:** Install and configure Docker

**Tasks:**
- Remove old Docker versions
- Add Docker official repository
- Install Docker CE and plugins
- Configure Docker daemon (logging, storage)
- Add user to docker group
- Create Kamal private network

**Docker Configuration:**
- Log driver: json-file
- Max log size: 10MB
- Max log files: 3
- Storage driver: overlay2

### 4. Ruby Role

**Purpose:** Install Ruby via rbenv

**Tasks:**
- Clone rbenv and ruby-build
- Install Ruby 3.3.6
- Set global Ruby version
- Install bundler 2.5.0
- Install kamal gem
- Configure bash profile

**Ruby Environment:**
- Version: 3.3.6
- Manager: rbenv
- Location: `/home/pulgamecanica-serv-pt/.rbenv`
- Bundler: 2.5.0
- Kamal: latest

### 5. PostgreSQL Client Role

**Purpose:** Install PostgreSQL client tools

**Tasks:**
- Add PostgreSQL official repository
- Install PostgreSQL 16 client
- Install libpq development libraries

**Why Client Only?**
- Database runs in Docker (via Kamal accessory)
- Client needed for Rails connections
- Dev libraries needed for pg gem

### 6. Node.js Role

**Purpose:** Install Node.js and Yarn

**Tasks:**
- Add NodeSource repository
- Install Node.js 20.x LTS
- Install Yarn globally

**Why Node.js?**
- Rails asset compilation
- JavaScript dependencies
- Tailwind CSS build process

## Server State After Provisioning

### Software Installed

| Software | Version | Location |
|----------|---------|----------|
| Docker | Latest CE | System |
| Ruby | 3.3.6 | rbenv |
| Bundler | 2.5.0 | rbenv gems |
| Kamal | Latest | rbenv gems |
| PostgreSQL Client | 16 | System |
| Node.js | 20.x LTS | System |
| Yarn | Latest | npm global |

### Security Configuration

- ✅ UFW firewall enabled
- ✅ fail2ban active
- ✅ Root login disabled
- ✅ Password authentication disabled
- ✅ Automatic security updates enabled

### System Resources

- **Swap:** 2GB
- **Swappiness:** 10 (minimal swapping)
- **Timezone:** UTC
- **Updates:** Automatic security updates

### Directory Structure Created

```
/home/pulgamecanica-serv-pt/
└── friendly_dev_blog/
    ├── current/              # Application code (deployment target)
    ├── shared/
    │   ├── .env.production  # Environment secrets
    │   ├── log/             # Application logs
    │   ├── tmp/             # Temporary files
    │   ├── storage/         # Active Storage files
    │   ├── pids/            # Process IDs
    │   └── sockets/         # Unix sockets
    └── backups/             # Database backups
```

## Deployment Workflow

### First-Time Deployment

```bash
# Step 1: Provision server (once)
make ansible-setup
# ⏱️  Time: ~10-15 minutes

# Step 2: Configure environment (manual, once)
ssh pulgamecanica-serv-pt@evil-penguin.com
nano ~/friendly_dev_blog/shared/.env.production
# Add: DATABASE_PASSWORD, SECRET_KEY_BASE, REGISTRY credentials

# Step 3: Deploy application
make ansible-deploy
# ⏱️  Time: ~5-10 minutes

# Step 4: Setup database
make db-setup
# ⏱️  Time: ~1-2 minutes

# Step 5: Verify
make status
make health
curl https://evil-penguin.com/up
```

### Regular Deployments

```bash
# After code changes
git push origin main
make ansible-deploy
make db-migrate  # if migrations exist
```

## Configuration Files

### ansible.cfg

```ini
[defaults]
inventory = ./inventory/hosts.yml
remote_user = pulgamecanica-serv-pt
become = True
forks = 10
gathering = smart
```

### inventory/hosts.yml

```yaml
production:
  hosts:
    evil-penguin.com:
  vars:
    ruby_version: "3.3.6"
    rails_version: "8.1.1"
    postgres_version: "16"
    swap_file_size_mb: 2048
```

## Idempotency

All Ansible roles are **idempotent** - safe to run multiple times:

- ✅ Won't reinstall if already present
- ✅ Won't reconfigure if already configured
- ✅ Only changes what needs changing
- ✅ Safe to re-run for updates

## Advanced Usage

### Run Specific Roles

```bash
# Only install Docker
cd ansible
ansible-playbook playbooks/setup-server.yml --tags docker

# Only security configuration
ansible-playbook playbooks/setup-server.yml --tags security
```

### Dry Run (Check Mode)

```bash
# See what would change without applying
make ansible-check
```

### Verbose Output

```bash
# Detailed output
cd ansible
ansible-playbook playbooks/setup-server.yml -v

# Very detailed (debug)
ansible-playbook playbooks/setup-server.yml -vvv
```

### Manual Ad-Hoc Commands

```bash
# Check disk space
cd ansible
ansible production -m shell -a "df -h"

# Check memory
ansible production -m shell -a "free -h"

# Check Docker containers
ansible production -m shell -a "docker ps"

# Restart a service
ansible production -m service -a "name=docker state=restarted" --become
```

## Troubleshooting

### Ansible Not Found

```bash
# macOS
brew install ansible

# Ubuntu/Debian
sudo apt update && sudo apt install ansible

# Verify
ansible --version
```

### Connection Refused

```bash
# Test SSH connection
ssh pulgamecanica-serv-pt@evil-penguin.com

# Test Ansible connectivity
make ansible-ping
```

### Permission Denied

```bash
# Ensure user has sudo without password
ssh pulgamecanica-serv-pt@evil-penguin.com "sudo -l"

# Add to sudoers if needed (on server)
echo "pulgamecanica-serv-pt ALL=(ALL) NOPASSWD:ALL" | sudo tee /etc/sudoers.d/pulgamecanica-serv-pt
```

### Role Failures

```bash
# Check Ansible logs
make ansible-logs

# Or full log
cat ansible/ansible.log

# Re-run with verbose output
cd ansible
ansible-playbook playbooks/setup-server.yml -vvv
```

### Docker Issues

```bash
# Verify Docker installation
ssh pulgamecanica-serv-pt@evil-penguin.com "docker --version"

# Check Docker service
ssh pulgamecanica-serv-pt@evil-penguin.com "sudo systemctl status docker"

# Restart Docker
ssh pulgamecanica-serv-pt@evil-penguin.com "sudo systemctl restart docker"
```

## Integration with Kamal

Ansible **provisions** the server, Kamal **deploys** the application:

1. **Ansible** (first time):
   - Install Docker
   - Install Ruby/Node.js
   - Configure security
   - Create directory structure

2. **Kamal** (every deployment):
   - Build Docker image
   - Push to registry
   - Deploy containers
   - Manage database accessory
   - Handle zero-downtime updates

## Benefits of Ansible Automation

### ✅ Consistency
- Same setup every time
- No manual configuration drift
- Documented in code

### ✅ Speed
- 10-15 minutes vs hours of manual setup
- Automated dependency installation
- Parallel execution

### ✅ Reproducibility
- Easy to provision new servers
- Disaster recovery
- Staging/production parity

### ✅ Version Control
- All configuration in git
- Track changes over time
- Rollback if needed

### ✅ Testing
- Dry-run before applying
- Check mode for safety
- Idempotent operations

## Security Best Practices

### ✅ Implemented

- Firewall configured (UFW)
- fail2ban protecting SSH
- No root login
- No password authentication
- Automatic security updates
- Minimal ports exposed

### 🔒 Additional Recommendations

1. **SSH Keys:** Use strong SSH keys (ed25519)
2. **Secrets:** Never commit secrets to git
3. **Updates:** Regular system updates
4. **Monitoring:** Setup log monitoring
5. **Backups:** Automated database backups

## Comparison: Manual vs Ansible

| Task | Manual Time | Ansible Time |
|------|-------------|--------------|
| System updates | 5-10 min | Automated |
| Install Docker | 10-15 min | Automated |
| Install Ruby | 15-20 min | Automated |
| Security setup | 20-30 min | Automated |
| Create directories | 5 min | Automated |
| **Total** | **~1-2 hours** | **~10-15 minutes** |

Plus: Ansible is **consistent**, **documented**, and **reproducible**.

## Next Steps After Ansible Setup

1. ✅ Server provisioned
2. Configure secrets: `ssh` to server, edit `.env.production`
3. Deploy: `make ansible-deploy`
4. Setup DB: `make db-setup`
5. Verify: `make status && make health`
6. Visit: https://evil-penguin.com

## Resources

- **Ansible Docs:** https://docs.ansible.com
- **Ansible Best Practices:** https://docs.ansible.com/ansible/latest/user_guide/playbooks_best_practices.html
- **Full Ansible README:** `ansible/README.md`
- **Deployment Guide:** `DEPLOYMENT.md`
- **Quick Start:** `QUICKSTART.md`

## Conclusion

You now have **fully automated server provisioning** using Ansible:

- ✅ **6 specialized roles** for different components
- ✅ **Idempotent playbooks** safe to re-run
- ✅ **Security hardened** server
- ✅ **Production-ready** environment
- ✅ **Integrated with Makefile** for easy execution
- ✅ **Comprehensive documentation**
- ✅ **10-15 minute** setup time

**Ready to provision evil-penguin.com!** 🚀

Run: `make ansible-setup`
