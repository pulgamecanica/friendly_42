# Deployment Guide - FriendlyBlog

Complete guide for deploying FriendlyBlog to evil-penguin.com using Kamal 2.0.

## Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Initial Setup](#initial-setup)
- [First Deployment](#first-deployment)
- [Common Operations](#common-operations)
- [Database Management](#database-management)
- [SSL/HTTPS](#sslhttps)
- [Troubleshooting](#troubleshooting)
- [Rollback Procedures](#rollback-procedures)

---

## Overview

**Infrastructure:**
- **Server:** evil-penguin.com (pulgamecanica-serv-pt@evil-penguin.com)
- **Deployment Tool:** Kamal 2.0
- **Container Orchestration:** Docker
- **Web Server/Proxy:** Traefik (with Let's Encrypt)
- **Database:** PostgreSQL 16 (containerized)
- **Ruby Version:** 3.3.6
- **Rails Version:** 8.1.1

**Architecture:**
- Single server deployment
- Dockerized application
- Traefik reverse proxy with automatic SSL/HTTPS
- PostgreSQL as Docker accessory
- Solid Queue for background jobs (in-process)
- Solid Cache for caching
- Active Storage for file uploads

---

## Prerequisites

### On Your Local Machine

1. **Ruby 3.3.6** installed (via rbenv or similar)
2. **Kamal gem** installed:
   ```bash
   gem install kamal
   ```

3. **Docker** (for building images locally - optional)

4. **SSH access** to the server without password:
   ```bash
   ssh pulgamecanica-serv-pt@evil-penguin.com
   ```

5. **GitHub Personal Access Token** (for GitHub Container Registry):
   - Go to GitHub → Settings → Developer settings → Personal access tokens
   - Generate new token with `write:packages` and `read:packages` scopes

### On The Server

The server should have:
- Docker installed (Kamal will install if needed)
- SSH access configured
- Firewall allowing ports 80, 443 (HTTP/HTTPS)

---

## Initial Setup

### 1. Configure Environment Variables

```bash
# Copy the environment template
make setup

# Edit .env.production and fill in your secrets
nano .env.production
```

**Required variables in `.env.production`:**

```bash
# Database password (use a strong random password)
FRIENDLY_DEV_BLOG_DATABASE_PASSWORD=your-secure-password
POSTGRES_PASSWORD=your-secure-password

# Rails secret key base (generate with: rails secret)
SECRET_KEY_BASE=your-secret-key-base

# GitHub Container Registry credentials
KAMAL_REGISTRY_USERNAME=your-github-username
KAMAL_REGISTRY_PASSWORD=ghp_your_github_token
```

**Generate a secret key base:**
```bash
rails secret
```

### 2. Verify Configuration

```bash
# Check environment variables are set
make env-check

# Test SSH connection
make connections

# Validate Kamal configuration
make local-validate
```

### 3. Setup Server Infrastructure

```bash
# Install Docker and setup the server (first time only)
make setup-server
```

This will:
- Install Docker on the server
- Setup Docker networks
- Configure Traefik proxy
- Create necessary volumes

---

## First Deployment

### 1. Deploy Everything

```bash
# Full deployment (database + application)
make deploy
```

This will:
1. Build the Docker image locally
2. Push to GitHub Container Registry
3. Setup PostgreSQL container
4. Deploy application container
5. Configure Traefik with SSL/HTTPS
6. Start health checks

**Expected time:** 5-10 minutes for first deployment

### 2. Setup Database

```bash
# Create database, run migrations, and seed data
make db-setup
```

Or manually:
```bash
kamal app exec 'bin/rails db:create'
kamal app exec 'bin/rails db:migrate'
kamal app exec 'bin/rails db:seed'
```

### 3. Verify Deployment

```bash
# Check application status
make status

# Check health endpoint
make health

# View logs
make logs
```

### 4. Access Your Application

- **HTTPS (production):** https://evil-penguin.com
- **Health check:** https://evil-penguin.com/up

---

## Common Operations

### Quick Reference

```bash
make help                 # Show all available commands
make deploy              # Full deployment
make redeploy            # Quick redeploy (skip build)
make restart             # Restart application
make logs                # Tail logs
make console             # Rails console
make shell               # Bash shell
make status              # Show status
```

### Deployment Workflows

**Standard deployment (after code changes):**
```bash
git pull origin main
make deploy
make db-migrate  # if there are migrations
```

**Quick redeploy (no code changes, just restart):**
```bash
make restart
```

**Emergency rollback:**
```bash
make rollback
```

### Application Management

**View logs:**
```bash
make logs              # Tail all logs
make logs-error        # Show only errors
make logs-last         # Last 100 lines
```

**Access Rails console:**
```bash
make console
```

**Access application shell:**
```bash
make shell
```

**Restart application:**
```bash
make restart
```

**Stop application:**
```bash
make stop
```

---

## Database Management

### Migrations

**Run migrations:**
```bash
make db-migrate
```

**Rollback last migration:**
```bash
make db-rollback
```

### Database Console Access

**Rails database console:**
```bash
make db-console
```

**Direct PostgreSQL access:**
```bash
make db-psql
```

### Backup and Restore

**Create backup:**
```bash
make db-backup
```

Backups are saved to `backups/db_backup_YYYYMMDD_HHMMSS.sql`

**Restore from backup:**
```bash
make db-restore BACKUP_FILE=backups/db_backup_20251205_120000.sql
```

**Automated backup script** (recommended to setup cron job):
```bash
# Add to server crontab (run daily at 2am)
0 2 * * * cd /path/to/app && make db-backup
```

### Database Operations

**Restart database:**
```bash
make db-restart
```

**View database logs:**
```bash
make db-logs
```

---

## SSL/HTTPS

### Let's Encrypt Configuration

SSL is automatically configured via Traefik and Let's Encrypt.

**Check SSL certificate:**
```bash
make ssl-check
```

**Force certificate renewal:**
```bash
make ssl-renew
```

### Rate Limiting

Let's Encrypt has rate limits:
- 50 certificates per registered domain per week
- 5 duplicate certificates per week

If you hit rate limits:
1. Wait for the limit to reset
2. SSL will be automatically provisioned when limits reset
3. The application will still work over HTTP in the meantime

**Note:** The deployment is configured for HTTPS, but will gracefully handle rate limiting scenarios.

### Troubleshooting SSL

**Check Traefik logs:**
```bash
make traefik-logs
```

**Verify Traefik is running:**
```bash
ssh pulgamecanica-serv-pt@evil-penguin.com "docker ps | grep traefik"
```

**Restart Traefik:**
```bash
kamal proxy restart
```

---

## Troubleshooting

### Application Won't Start

1. **Check logs:**
   ```bash
   make logs
   ```

2. **Check health endpoint:**
   ```bash
   make health
   ```

3. **Verify environment variables:**
   ```bash
   make local-env
   ```

4. **Check Docker containers:**
   ```bash
   make status
   ```

### Database Connection Issues

1. **Check database is running:**
   ```bash
   make db-logs
   ssh pulgamecanica-serv-pt@evil-penguin.com "docker ps | grep postgres"
   ```

2. **Restart database:**
   ```bash
   make db-restart
   ```

3. **Check database password:**
   Ensure `FRIENDLY_DEV_BLOG_DATABASE_PASSWORD` matches in both:
   - `.env.production`
   - The running database container

### Build Failures

1. **Check Docker is running:**
   ```bash
   docker info
   ```

2. **Clean up old images:**
   ```bash
   make clean
   ```

3. **Rebuild from scratch:**
   ```bash
   make build
   make push
   make redeploy
   ```

### SSH Connection Issues

**Test connection:**
```bash
make connections
```

**Common fixes:**
- Ensure SSH key is added to ssh-agent: `ssh-add ~/.ssh/id_rsa`
- Check SSH config in `~/.ssh/config`
- Verify server is accessible: `ping evil-penguin.com`

### Out of Memory

If the server runs out of memory:

1. **Check current usage:**
   ```bash
   ssh pulgamecanica-serv-pt@evil-penguin.com "free -h"
   ```

2. **Reduce concurrency** in `config/deploy.yml`:
   ```yaml
   env:
     clear:
       WEB_CONCURRENCY: 1  # Reduce from 2
       RAILS_MAX_THREADS: 3  # Reduce from 5
   ```

3. **Redeploy:**
   ```bash
   make deploy
   ```

---

## Rollback Procedures

### Quick Rollback

**Rollback to previous version:**
```bash
make rollback
```

This will:
1. Switch back to the previous Docker image
2. Restart the application
3. Keep database as-is (migrations stay applied)

### Full Rollback with Database

If you need to rollback database migrations:

1. **Rollback application:**
   ```bash
   make rollback
   ```

2. **Rollback migrations:**
   ```bash
   make db-rollback  # Rollback once
   # Or rollback multiple steps
   kamal app exec 'bin/rails db:rollback STEP=3'
   ```

3. **Or restore from backup:**
   ```bash
   make db-restore BACKUP_FILE=backups/db_backup_BEFORE_DEPLOY.sql
   ```

### Emergency Procedures

**Complete shutdown:**
```bash
make down
```

**Restart everything:**
```bash
make db-start
make deploy
```

**Nuclear option (remove everything):**
```bash
kamal down
# Then redeploy from scratch
make setup-server
make deploy
make db-setup
```

---

## Monitoring and Maintenance

### Regular Maintenance Tasks

**Weekly:**
- Check logs for errors: `make logs-error`
- Verify SSL certificate: `make ssl-check`
- Review application status: `make status`

**Monthly:**
- Create database backup: `make db-backup`
- Clean old Docker images: `make clean`
- Review and update dependencies

### Health Monitoring

**Application health:**
```bash
make health
```

**Automated monitoring** (setup externally):
- UptimeRobot: https://uptimerobot.com
- Pingdom: https://www.pingdom.com
- Monitor: https://evil-penguin.com/up

### Log Management

Logs are rotated automatically:
- Max size: 10MB per file
- Max files: 3
- Total max logs: ~30MB

**View logs by type:**
```bash
make logs           # Application logs
make db-logs        # Database logs
make traefik-logs   # Proxy logs
```

---

## Security Best Practices

### Secrets Management

1. **Never commit secrets:**
   - `.env.production` is in `.gitignore`
   - `config/master.key` is in `.gitignore`

2. **Rotate secrets regularly:**
   ```bash
   # Generate new secret key base
   rails secret
   # Update .env.production
   # Redeploy
   make deploy
   ```

3. **Use environment variables:**
   All secrets should be in `.env.production` or environment

### Server Security

1. **Keep Docker updated:**
   ```bash
   ssh pulgamecanica-serv-pt@evil-penguin.com "sudo apt update && sudo apt upgrade"
   ```

2. **Firewall rules:**
   - Only allow ports 22 (SSH), 80 (HTTP), 443 (HTTPS)

3. **Regular security updates:**
   ```bash
   bundle update  # Update gems
   make deploy    # Deploy updates
   ```

### Database Security

1. **Strong password:** Use a randomly generated password
2. **Local binding:** Database only accessible from localhost
3. **Regular backups:** `make db-backup`
4. **Encrypted backups:** Store backups securely

---

## Advanced Configuration

### Custom Domain/Subdomain

To deploy to a subdomain (e.g., `blog.evil-penguin.com`):

1. Update `config/deploy.yml`:
   ```yaml
   proxy:
     host: blog.evil-penguin.com

   servers:
     web:
       labels:
         traefik.http.routers.friendly_dev_blog.rule: Host(`blog.evil-penguin.com`)
   ```

2. Update `config/environments/production.rb`:
   ```ruby
   config.hosts = ["blog.evil-penguin.com", /.*\.evil-penguin\.com/]
   config.action_mailer.default_url_options = { host: "blog.evil-penguin.com", protocol: "https" }
   ```

3. Redeploy:
   ```bash
   make deploy
   ```

### Multiple Environments

For staging environment:

1. Create `config/deploy.staging.yml`
2. Create `.kamal/secrets-staging`
3. Deploy with: `kamal deploy -d staging`

---

## Support and Resources

### Documentation

- **Kamal:** https://kamal-deploy.org
- **Rails 8:** https://guides.rubyonrails.org
- **Traefik:** https://doc.traefik.io/traefik/

### Quick Commands Cheatsheet

```bash
# Deployment
make deploy              # Full deploy
make restart             # Restart app
make rollback            # Rollback

# Database
make db-migrate          # Run migrations
make db-backup           # Backup database
make db-console          # DB console

# Debugging
make logs                # View logs
make console             # Rails console
make shell               # Shell access

# Maintenance
make status              # Check status
make health              # Health check
make clean               # Clean old images
```

---

## Conclusion

This deployment setup follows industry best practices:

- ✅ Containerized deployment with Docker
- ✅ Zero-downtime deployments
- ✅ Automatic SSL/HTTPS with Let's Encrypt
- ✅ Database backups and restore procedures
- ✅ Comprehensive logging and monitoring
- ✅ Easy rollback procedures
- ✅ Secrets management
- ✅ Health checks

For questions or issues, refer to the troubleshooting section or check application logs.
