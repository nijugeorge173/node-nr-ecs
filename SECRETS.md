# Secrets Management Guide

This guide explains how to securely handle the New Relic license key and other sensitive data in your Docker Compose setup.

## Current Setup

Your application currently has the license key hardcoded in `docker-compose.yml`. Here are several secure alternatives:

## Method 1: Docker Compose Secrets (Most Secure)

Docker Compose can mount secrets as files inside containers, which is more secure than environment variables.

### Setup

1. **Run the setup script:**
   ```bash
   ./setup-secrets.sh
   ```

2. **Or manually create the secret:**
   ```bash
   mkdir -p secrets
   echo "YOUR_LICENSE_KEY_HERE" > secrets/newrelic_license_key.txt
   chmod 600 secrets/newrelic_license_key.txt
   ```

3. **Start with secrets:**
   ```bash
   docker-compose -f docker-compose.secrets.yml up --build
   ```

### How it works

- The license key is stored in `secrets/newrelic_license_key.txt`
- Docker mounts it as `/run/secrets/newrelic_license_key` inside the container
- The application reads from the file instead of environment variables
- The `secrets/` directory is ignored by git

## Method 2: Environment File (Good for Development)

Use a separate `.env` file that's not committed to git.

### Setup

1. **Use the existing .env file:**
   ```bash
   cp .env.example .env
   # Edit .env with your actual license key
   ```

2. **Start with env file:**
   ```bash
   docker-compose -f docker-compose.env.yml up --build
   ```

## Method 3: Environment Variables (Current Method)

Pass secrets via environment variables when running Docker Compose.

### Setup

```bash
export NEW_RELIC_LICENSE_KEY="your_license_key_here"
docker-compose up --build
```

## Method 4: External Secrets (Production)

For production environments, integrate with external secret management:

### AWS Secrets Manager
```yaml
services:
  app:
    environment:
      - NEW_RELIC_LICENSE_KEY_ARN=arn:aws:secretsmanager:region:account:secret:name
```

### HashiCorp Vault
```yaml
services:
  app:
    environment:
      - VAULT_ADDR=https://vault.example.com
      - VAULT_TOKEN_FILE=/run/secrets/vault_token
```

## Security Comparison

| Method | Security Level | Use Case |
|--------|---------------|----------|
| Docker Secrets | High | Local development, single-node Docker |
| Environment File | Medium | Local development |
| Environment Variables | Low | CI/CD, temporary setups |
| External Secrets | Highest | Production environments |

## Best Practices

### ✅ Do:
- Use Docker secrets for local development
- Use external secret managers in production
- Set proper file permissions (600) on secret files
- Add secrets directories to .gitignore
- Rotate secrets regularly

### ❌ Don't:
- Commit secrets to git
- Use environment variables in production
- Share secret files via email or chat
- Log secret values
- Use the same secrets across environments

## Troubleshooting

### Secret not found
```bash
# Check if secret file exists
ls -la secrets/

# Check file permissions
ls -la secrets/newrelic_license_key.txt

# Check Docker secret mounting
docker-compose -f docker-compose.secrets.yml exec app ls -la /run/secrets/
```

### Application can't read secret
```bash
# Check container logs
docker-compose -f docker-compose.secrets.yml logs app

# Test secret reading
docker-compose -f docker-compose.secrets.yml exec app cat /run/secrets/newrelic_license_key
```

## Migration Guide

### From hardcoded to secrets:

1. **Stop current containers:**
   ```bash
   docker-compose down
   ```

2. **Set up secrets:**
   ```bash
   ./setup-secrets.sh
   ```

3. **Start with secrets:**
   ```bash
   docker-compose -f docker-compose.secrets.yml up --build
   ```

4. **Verify it works:**
   ```bash
   curl http://localhost:3000/health
   ```

5. **Remove hardcoded values from docker-compose.yml**

## File Structure

```
├── docker-compose.yml           # Original with hardcoded values
├── docker-compose.secrets.yml   # Using Docker secrets
├── docker-compose.env.yml       # Using .env file
├── secrets/                     # Git-ignored secrets directory
│   └── newrelic_license_key.txt
├── setup-secrets.sh            # Setup script
└── SECRETS.md                  # This guide
```

## Additional Security

For enhanced security, consider:

1. **File encryption:**
   ```bash
   gpg -c secrets/newrelic_license_key.txt
   ```

2. **Secret scanning:**
   ```bash
   # Install git-secrets
   git secrets --install
   git secrets --register-aws
   ```

3. **Regular audits:**
   ```bash
   # Check for exposed secrets
   git log --all --full-history -- secrets/
   ```