#!/bin/bash
# Generate secrets for .env.production

echo "=== Generating Production Secrets ==="
echo ""

# Generate database password
echo "1. Database Password:"
DB_PASSWORD=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
echo "   FRIENDLY_DEV_BLOG_DATABASE_PASSWORD=$DB_PASSWORD"
echo "   POSTGRES_PASSWORD=$DB_PASSWORD"
echo ""

# Generate secret key base (Rails)
echo "2. Secret Key Base:"
if command -v rails >/dev/null 2>&1; then
    SECRET_KEY=$(rails secret)
    echo "   SECRET_KEY_BASE=$SECRET_KEY"
else
    # Fallback if rails not available
    SECRET_KEY=$(openssl rand -hex 64)
    echo "   SECRET_KEY_BASE=$SECRET_KEY"
fi
echo ""

echo "=== Instructions ==="
echo "1. Copy the values above"
echo "2. Edit .env.production: nano .env.production"
echo "3. Replace placeholder values with generated secrets"
echo "4. Save and test: make env-check"
echo ""
echo "⚠️  SECURITY: Keep these secrets safe! Never commit to git."
