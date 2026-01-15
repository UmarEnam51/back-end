#!/bin/bash

echo "=== Deployment Sistem Takjil Jogja ==="

# 1. Clone repository
echo "1. Cloning repository..."
git clone https://gitlab.com/takjil-jogja/sistem-takjil.git
cd sistem-takjil

# 2. Setup environment
echo "2. Setting up environment..."
cp .env.example .env
# Edit .env file with your values

# 3. Build and deploy with Docker
echo "3. Building Docker containers..."
docker-compose -f deployment/docker-compose.yml up -d --build

# 4. Setup SSL certificates
echo "4. Setting up SSL certificates..."
docker-compose -f deployment/docker-compose.yml run --rm certbot

# 5. Restart nginx with SSL
echo "5. Restarting nginx..."
docker-compose -f deployment/docker-compose.yml restart nginx

# 6. Show status
echo "6. Checking status..."
docker-compose -f deployment/docker-compose.yml ps

echo "=== Deployment selesai ==="
echo "Aplikasi dapat diakses di:"
echo "- https://takjil.jogjakota.go.id"
echo "- Admin: https://takjil.jogjakota.go.id/admin"
echo "- Subdomain: *.takjil.jogjakota.go.id"
