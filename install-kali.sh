#!/bin/bash

echo "=== INSTALASI TAKJIL JOGJA UNTUK KALI LINUX ==="

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}[✓]${NC} $1"; }
print_error() { echo -e "${RED}[✗]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[!]${NC} $1"; }

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    print_error "Jangan jalankan script ini sebagai root!"
    exit 1
fi

# 1. Install PHP extensions
print_warning "Installing PHP extensions..."
sudo apt update
sudo apt install -y php8.4 php8.4-cli php8.4-common php8.4-mbstring \
php8.4-xml php8.4-curl php8.4-zip php8.4-bcmath php8.4-tokenizer \
php8.4-pgsql php8.4-gd php8.4-dom php8.4-simplexml php8.4-intl

# 2. Install PostgreSQL
print_warning "Installing PostgreSQL..."
sudo apt install -y postgresql postgresql-contrib
sudo systemctl start postgresql
sudo systemctl enable postgresql

# 3. Create database
print_warning "Creating database..."
sudo -u postgres psql -c "DROP DATABASE IF EXISTS takjil_jogja;" 2>/dev/null
sudo -u postgres psql -c "CREATE DATABASE takjil_jogja;" 2>/dev/null
sudo -u postgres psql -c "CREATE USER takjil_user WITH PASSWORD 'password123';" 2>/dev/null
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE takjil_jogja TO takjil_user;" 2>/dev/null

# 4. Create Laravel project
print_warning "Creating Laravel project..."
cd ~/takjil-jogja
if [ -d "backend-laravel" ]; then
    rm -rf backend-laravel
fi

composer create-project --prefer-dist laravel/laravel backend-laravel --ignore-platform-reqs

if [ $? -ne 0 ]; then
    print_error "Failed to create Laravel project"
    exit 1
fi

cd backend-laravel
print_success "Laravel project created"

# 5. Configure Laravel
print_warning "Configuring Laravel..."
cp .env.example .env
php artisan key:generate

# Update .env for PostgreSQL
sed -i 's/DB_CONNECTION=mysql/DB_CONNECTION=pgsql/' .env
sed -i 's/DB_HOST=127.0.0.1/DB_HOST=localhost/' .env
sed -i 's/DB_PORT=3306/DB_PORT=5432/' .env
sed -i 's/DB_DATABASE=laravel/DB_DATABASE=takjil_jogja/' .env
sed -i 's/DB_USERNAME=root/DB_USERNAME=takjil_user/' .env
sed -i 's/DB_PASSWORD=/DB_PASSWORD=password123/' .env

# 6. Install additional packages
print_warning "Installing additional packages..."
composer require laravel/sanctum
composer require laravel/socialite

php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"

# 7. Run migrations
print_warning "Running migrations..."
php artisan migrate --force

# 8. Create storage link
php artisan storage:link

# 9. Create simple API structure
print_warning "Creating API structure..."

# Create Models directory
mkdir -p app/Models app/Http/Controllers/Api

# Create User model
cat > app/Models/User.php << 'EOF'
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'email',
        'password',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
    ];
}
EOF

# Create API route
cat > routes/api.php << 'EOF'
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'success' => true,
        'message' => 'Takjil Jogja API',
        'version' => '1.0.0',
        'endpoints' => [
            'GET /api' => 'API Status',
            'POST /api/register' => 'Register user',
            'POST /api/login' => 'Login user',
            'GET /api/user' => 'Get user info (authenticated)',
            'POST /api/logout' => 'Logout'
        ]
    ]);
});

Route::post('/register', function (Request $request) {
    $request->validate([
        'name' => 'required|string',
        'email' => 'required|email|unique:users',
        'password' => 'required|min:8'
    ]);

    $user = \App\Models\User::create([
        'name' => $request->name,
        'email' => $request->email,
        'password' => bcrypt($request->password)
    ]);

    $token = $user->createToken('auth_token')->plainTextToken;

    return response()->json([
        'success' => true,
        'message' => 'User registered successfully',
        'user' => $user,
        'token' => $token
    ]);
});

Route::post('/login', function (Request $request) {
    $request->validate([
        'email' => 'required|email',
        'password' => 'required'
    ]);

    if (!Auth::attempt($request->only('email', 'password'))) {
        return response()->json([
            'success' => false,
            'message' => 'Invalid credentials'
        ], 401);
    }

    $user = Auth::user();
    $token = $user->createToken('auth_token')->plainTextToken;

    return response()->json([
        'success' => true,
        'message' => 'Login successful',
        'user' => $user,
        'token' => $token
    ]);
});

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', function (Request $request) {
        return response()->json([
            'success' => true,
            'user' => $request->user()
        ]);
    });

    Route::post('/logout', function (Request $request) {
        $request->user()->currentAccessToken()->delete();
        
        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully'
        ]);
    });
});
EOF

# Create a simple web route
cat > routes/web.php << 'EOF'
<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/dashboard', function () {
    return 'Takjil Jogja Dashboard - Coming Soon';
});
EOF

# 10. Create welcome view
cat > resources/views/welcome.blade.php << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Takjil Jogja Backend</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            min-height: 100vh;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: rgba(255, 255, 255, 0.1);
            padding: 30px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
        }
        h1 {
            color: white;
            text-align: center;
            margin-bottom: 30px;
        }
        .card {
            background: rgba(255, 255, 255, 0.2);
            padding: 20px;
            margin: 15px 0;
            border-radius: 10px;
        }
        .endpoint {
            font-family: monospace;
            background: rgba(0,0,0,0.3);
            padding: 10px;
            border-radius: 5px;
            margin: 5px 0;
        }
        .btn {
            display: inline-block;
            padding: 10px 20px;
            background: #4CAF50;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            margin: 5px;
        }
        .btn:hover {
            background: #45a049;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🕌 Takjil Jogja Backend API</h1>
        <p style="text-align: center;">Pemerintah Kota Yogyakarta - Sistem Takjil Terpusat 1447 H</p>
        
        <div class="card">
            <h3>🎯 API Status: <span style="color: #4CAF50;">Operational</span></h3>
            <p>Backend server is running successfully!</p>
        </div>
        
        <div class="card">
            <h3>🔗 Available Endpoints:</h3>
            <div class="endpoint">GET <a href="/api" style="color: #ffcc00;">/api</a> - API Status</div>
            <div class="endpoint">POST /api/register - Register new user</div>
            <div class="endpoint">POST /api/login - User login</div>
            <div class="endpoint">GET /api/user - Get user info (authenticated)</div>
            <div class="endpoint">POST /api/logout - Logout user</div>
        </div>
        
        <div class="card">
            <h3>🚀 Quick Actions:</h3>
            <a href="/api" class="btn">Test API</a>
            <a href="http://localhost:8000/phpmyadmin" class="btn">Database</a>
            <a href="/dashboard" class="btn">Dashboard</a>
        </div>
        
        <div class="card">
            <h3>📊 Server Information:</h3>
            <p><strong>PHP Version:</strong> <?php echo phpversion(); ?></p>
            <p><strong>Laravel Version:</strong> <?php echo app()->version(); ?></p>
            <p><strong>Database:</strong> PostgreSQL (takjil_jogja)</p>
            <p><strong>Server Time:</strong> <?php echo date('Y-m-d H:i:s'); ?></p>
        </div>
        
        <div style="text-align: center; margin-top: 30px; color: rgba(255,255,255,0.7);">
            <p>© 2026 Pemerintah Kota Yogyakarta - All rights reserved</p>
            <p>Contact: siktyone@gmail.com | 0856-000-14</p>
        </div>
    </div>
</body>
</html>
EOF

# 11. Set permissions
print_warning "Setting permissions..."
chmod -R 775 storage bootstrap/cache

print_success "Installation complete!"
echo ""
echo "========================================"
echo "TAKJIL JOGJA BACKEND INSTALLED SUCCESSFULLY!"
echo "========================================"
echo ""
echo "To start the server:"
echo "  cd ~/takjil-jogja/backend-laravel"
echo "  php artisan serve --host=0.0.0.0 --port=8000"
echo ""
echo "Access the application:"
echo "  Web Interface: http://localhost:8000"
echo "  API: http://localhost:8000/api"
echo ""
echo "Database Information:"
echo "  Name: takjil_jogja"
echo "  User: takjil_user"
echo "  Password: password123"
echo "========================================"
