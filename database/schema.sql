-- Database: takjil_jogja
CREATE DATABASE takjil_jogja;
\c takjil_jogja;

-- Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (for all users: admin, masjid admin, donatur)
CREATE TABLE users (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password VARCHAR(255),
    google_id VARCHAR(255) UNIQUE,
    avatar VARCHAR(500),
    role VARCHAR(50) DEFAULT 'donatur' CHECK (role IN ('super_admin', 'admin', 'masjid_admin', 'donatur')),
    email_verified_at TIMESTAMP,
    is_active BOOLEAN DEFAULT true,
    remember_token VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Masjid table
CREATE TABLE masjids (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    subdomain VARCHAR(100) UNIQUE NOT NULL,
    full_address TEXT NOT NULL,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    contact_person VARCHAR(255),
    phone VARCHAR(20),
    email VARCHAR(255),
    capacity_per_day INTEGER DEFAULT 50,
    logo_url VARCHAR(500),
    description TEXT,
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'rejected', 'suspended')),
    verification_code VARCHAR(100),
    verified_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Ramadan days table
CREATE TABLE ramadan_days (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    masjid_id UUID REFERENCES masjids(id) ON DELETE CASCADE,
    day_number INTEGER NOT NULL,
    date DATE NOT NULL,
    status VARCHAR(50) DEFAULT 'available' CHECK (status IN ('available', 'booked', 'taken')),
    donatur_id UUID REFERENCES users(id),
    booking_code VARCHAR(50),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(masjid_id, day_number)
);

-- Donations table
CREATE TABLE donations (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    masjid_id UUID REFERENCES masjids(id) ON DELETE CASCADE,
    donatur_id UUID REFERENCES users(id) ON DELETE CASCADE,
    ramadan_day_id UUID REFERENCES ramadan_days(id) ON DELETE CASCADE,
    donation_type VARCHAR(100) NOT NULL,
    quantity INTEGER DEFAULT 1,
    special_request TEXT,
    status VARCHAR(50) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'delivered', 'cancelled')),
    confirmation_token VARCHAR(100),
    confirmed_at TIMESTAMP,
    reminder_sent_h3 BOOLEAN DEFAULT false,
    reminder_sent_h1 BOOLEAN DEFAULT false,
    reminder_sent_h0 BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- News table
CREATE TABLE news (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    excerpt TEXT,
    content TEXT NOT NULL,
    image_url VARCHAR(500),
    category VARCHAR(100),
    author_id UUID REFERENCES users(id),
    is_published BOOLEAN DEFAULT false,
    published_at TIMESTAMP,
    views INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Notifications table
CREATE TABLE notifications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSONB,
    is_read BOOLEAN DEFAULT false,
    read_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Settings table
CREATE TABLE settings (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    key VARCHAR(100) UNIQUE NOT NULL,
    value TEXT,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default admin
INSERT INTO users (name, email, phone, password, role, email_verified_at, is_active) 
VALUES (
    'Admin Takjil Jogja',
    'siktyone@gmail.com',
    '6285600014',
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', -- password
    'super_admin',
    NOW(),
    true
);

-- Insert default settings
INSERT INTO settings (key, value, description) VALUES
('admin_email', 'siktyone@gmail.com', 'Email administrator utama'),
('admin_phone', '6285600014', 'Nomor WhatsApp administrator'),
('ramadan_year', '1447', 'Tahun Hijriah Ramadan'),
('ramadan_start_date', '2026-02-27', 'Tanggal mulai Ramadan'),
('registration_open', 'true', 'Pendaftaran masjid dibuka'),
('max_masjid_capacity', '200', 'Jumlah maksimal masjid terdaftar');

-- Create indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_masjids_subdomain ON masjids(subdomain);
CREATE INDEX idx_masjids_status ON masjids(status);
CREATE INDEX idx_ramadan_days_masjid_date ON ramadan_days(masjid_id, date);
CREATE INDEX idx_donations_status ON donations(status);
CREATE INDEX idx_notifications_user ON notifications(user_id);
