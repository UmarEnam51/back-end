import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider } from './contexts/AuthContext';
import PrivateRoute from './components/PrivateRoute';
import AdminRoute from './components/AdminRoute';
import MasjidAdminRoute from './components/MasjidAdminRoute';

// Pages
import LoginPage from './pages/LoginPage';
import RegisterPage from './pages/RegisterPage';
import HomePage from './pages/HomePage';
import MasjidRegistrationPage from './pages/MasjidRegistrationPage';
import AdminDashboard from './pages/admin/AdminDashboard';
import MasjidDashboard from './pages/masjid/MasjidDashboard';
import SubdomainPage from './pages/SubdomainPage';

function App() {
  return (
    <AuthProvider>
      <Router>
        <Routes>
          {/* Public routes */}
          <Route path="/login" element={<LoginPage />} />
          <Route path="/register" element={<RegisterPage />} />
          <Route path="/masjid/register" element={<MasjidRegistrationPage />} />
          
          {/* Main website */}
          <Route path="/" element={<HomePage />} />
          
          {/* Subdomain routes */}
          <Route path="/subdomain/:subdomain/*" element={<SubdomainPage />} />
          
          {/* Protected routes */}
          <Route path="/admin/*" element={
            <PrivateRoute>
              <AdminRoute>
                <AdminDashboard />
              </AdminRoute>
            </PrivateRoute>
          } />
          
          <Route path="/dashboard/*" element={
            <PrivateRoute>
              <MasjidAdminRoute>
                <MasjidDashboard />
              </MasjidAdminRoute>
            </PrivateRoute>
          } />
        </Routes>
      </Router>
    </AuthProvider>
  );
}

export default App;
