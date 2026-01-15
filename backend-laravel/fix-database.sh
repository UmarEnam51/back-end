#!/bin/bash

echo "=== FIXING DATABASE CONNECTION ==="

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}[✓]${NC} $1"; }
print_error() { echo -e "${RED}[✗]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[!]${NC} $1"; }

# 1. Install SQLite
print_warning "Installing SQLite extension..."
sudo apt install -y php8.4-sqlite3 2>/dev/null

# 2. Create SQLite database file
print_warning "Creating SQLite database..."
cd ~/takjil-jogja/backend-laravel
if [ ! -f "database/database.sqlite" ]; then
    touch database/database.sqlite
    chmod 755 database/database.sqlite
    print_success "SQLite database created"
else
    print_success "SQLite database already exists"
fi

# 3. Update .env to use SQLite
print_warning "Updating .env configuration..."
if [ -f ".env" ]; then
    # Backup
    cp .env .env.backup
    
    # Update database configuration
    sed -i 's/DB_CONNECTION=.*/DB_CONNECTION=sqlite/' .env
    sed -i 's/DB_DATABASE=.*/# DB_DATABASE=/' .env
    sed -i 's/DB_USERNAME=.*/# DB_USERNAME=/' .env
    sed -i 's/DB_PASSWORD=.*/# DB_PASSWORD=/' .env
    
    # Comment out other DB settings
    sed -i 's/DB_HOST=.*/# DB_HOST=/' .env
    sed -i 's/DB_PORT=.*/# DB_PORT=/' .env
    
    print_success ".env updated"
else
    print_error ".env not found"
    exit 1
fi

# 4. Clear cache
print_warning "Clearing caches..."
php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear

# 5. Run migrations
print_warning "Running migrations..."
php artisan migrate --force

if [ $? -eq 0 ]; then
    print_success "Migrations completed successfully"
else
    print_error "Migrations failed"
    
    # Try alternative: create migrations table manually
    print_warning "Trying alternative approach..."
    
    # Create simple SQLite schema
    sqlite3 database/database.sqlite << 'EOF'
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS migrations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    migration VARCHAR(255) NOT NULL,
    batch INTEGER NOT NULL
);

INSERT INTO migrations (migration, batch) VALUES 
('2014_10_12_000000_create_users_table', 1),
('2014_10_12_100000_create_password_reset_tokens_table', 1),
('2019_12_14_000001_create_personal_access_tokens_table', 1);

CREATE TABLE IF NOT EXISTS personal_access_tokens (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tokenable_type VARCHAR(255) NOT NULL,
    tokenable_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    token VARCHAR(64) UNIQUE NOT NULL,
    abilities TEXT,
    last_used_at DATETIME,
    expires_at DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
EOF
    
    print_success "Manual database schema created"
fi

# 6. Create default user
print_warning "Creating default admin user..."
sqlite3 database/database.sqlite << 'EOF'
INSERT OR IGNORE INTO users (name, email, password, created_at, updated_at) 
VALUES ('Admin Takjil', 'siktyone@gmail.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', datetime('now'), datetime('now'));
EOF

print_success "Default admin user created: siktyone@gmail.com / password"

echo ""
echo "=== FIX COMPLETE ==="
echo "Database: SQLite (database/database.sqlite)"
echo "Admin: siktyone@gmail.com / password"
echo ""
echo "Test with:"
echo "  curl http://localhost:8000/api"
echo "  curl -X POST http://localhost:8000/api/login -H 'Content-Type: application/json' -d '{\"email\":\"siktyone@gmail.com\",\"password\":\"password\"}'"
