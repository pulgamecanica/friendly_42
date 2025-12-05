# Quick Start - Deploy to evil-penguin.com

Get your Rails app deployed to production in 5 minutes.

## Prerequisites

- Ruby 3.3.6 installed
- SSH access to `pulgamecanica-serv-pt@evil-penguin.com` (password-less)
- GitHub account with Personal Access Token

## Step 1: Install Kamal

```bash
gem install kamal
```

## Step 2: Setup Environment

```bash
# Copy environment template and edit
make setup
nano .env.production
```

**Fill in these required values:**

```bash
# Generate database password (use a password manager or: openssl rand -base64 32)
FRIENDLY_DEV_BLOG_DATABASE_PASSWORD=<your-strong-password>
POSTGRES_PASSWORD=<same-as-above>

# Generate secret key base
SECRET_KEY_BASE=$(rails secret)  # Run 'rails secret' to generate

# GitHub Container Registry (create token at github.com/settings/tokens)
KAMAL_REGISTRY_USERNAME=<your-github-username>
KAMAL_REGISTRY_PASSWORD=<your-github-personal-access-token>
```

## Step 3: Setup Server (First Time Only)

```bash
# Test SSH connection
make connections

# Setup Docker on server
make setup-server
```

## Step 4: Deploy!

```bash
# Deploy everything
make deploy

# Setup database
make db-setup
```

## Step 5: Verify

```bash
# Check status
make status

# View logs
make logs

# Check health
make health
```

Visit: **https://evil-penguin.com**

## Common Commands

```bash
make deploy       # Deploy latest code
make restart      # Restart app
make logs         # View logs
make console      # Rails console
make db-migrate   # Run migrations
make db-backup    # Backup database
make help         # See all commands
```

## Troubleshooting

**Can't connect to server?**
```bash
ssh pulgamecanica-serv-pt@evil-penguin.com
```

**Build failing?**
```bash
make env-check
```

**SSL not working?**
- Let's Encrypt may be rate limited
- Check: `make ssl-check`
- App still works over HTTP

## Next Steps

- Read full [DEPLOYMENT.md](DEPLOYMENT.md) for detailed guide
- Setup automated backups: `make db-backup`
- Configure monitoring (UptimeRobot, etc.)
- Review logs regularly: `make logs-error`

## Emergency Rollback

```bash
make rollback
```

## Get Help

```bash
make help         # Show all commands
make details      # Show deployment info
```

---

**Need more details?** See [DEPLOYMENT.md](DEPLOYMENT.md)
