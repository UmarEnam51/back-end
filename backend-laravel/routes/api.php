<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\MasjidController;
use App\Http\Controllers\DonationController;
use App\Http\Controllers\NewsController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\AdminController;

// Public routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/login/google', [AuthController::class, 'googleLogin']);
Route::get('/news', [NewsController::class, 'index']);
Route::get('/masjids', [MasjidController::class, 'index']);
Route::get('/masjids/{subdomain}', [MasjidController::class, 'showBySubdomain']);

// Protected routes
Route::middleware('auth:sanctum')->group(function () {
    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);
    
    // Donatur routes
    Route::post('/donations', [DonationController::class, 'store']);
    Route::get('/my-donations', [DonationController::class, 'myDonations']);
    
    // Masjid Admin routes
    Route::middleware('role:masjid_admin')->group(function () {
        Route::get('/masjid/dashboard', [DashboardController::class, 'masjidDashboard']);
        Route::get('/masjid/donations', [DonationController::class, 'masjidDonations']);
        Route::put('/donations/{id}/confirm', [DonationController::class, 'confirm']);
        Route::post('/masjid/reminders', [DashboardController::class, 'sendReminders']);
        Route::get('/masjid/export/{type}', [DashboardController::class, 'export']);
    });
    
    // Admin routes
    Route::middleware('role:admin,super_admin')->group(function () {
        Route::get('/admin/dashboard', [DashboardController::class, 'adminDashboard']);
        Route::get('/admin/masjids/pending', [AdminController::class, 'pendingMasjids']);
        Route::put('/admin/masjids/{id}/approve', [AdminController::class, 'approveMasjid']);
        Route::put('/admin/masjids/{id}/reject', [AdminController::class, 'rejectMasjid']);
        Route::apiResource('news', NewsController::class)->except(['index', 'show']);
    });
    
    // Super Admin routes
    Route::middleware('role:super_admin')->group(function () {
        Route::apiResource('users', UserController::class);
        Route::put('/settings/{key}', [AdminController::class, 'updateSetting']);
    });
});
