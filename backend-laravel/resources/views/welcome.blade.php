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
