<?php

namespace App\Http\Controllers;

use App\Models\Masjid;
use App\Models\RamadanDay;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use App\Mail\MasjidRegistrationMail;
use App\Mail\AdminNotificationMail;

class MasjidController extends Controller
{
    public function index()
    {
        $masjids = Masjid::where('status', 'active')
            ->withCount(['ramadanDays as available_days' => function($query) {
                $query->where('status', 'available');
            }])
            ->get();
            
        return response()->json($masjids);
    }

    public function showBySubdomain($subdomain)
    {
        $masjid = Masjid::where('subdomain', $subdomain)
            ->where('status', 'active')
            ->with(['ramadanDays' => function($query) {
                $query->orderBy('day_number');
            }])
            ->firstOrFail();
            
        return response()->json($masjid);
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'full_address' => 'required|string',
            'contact_person' => 'required|string|max:255',
            'phone' => 'required|string|max:20',
            'email' => 'required|email',
            'capacity_per_day' => 'required|integer|min:10',
            'user_id' => 'required|exists:users,id'
        ]);

        DB::beginTransaction();
        
        try {
            // Generate subdomain
            $baseSubdomain = strtolower(preg_replace('/[^a-z0-9]/', '', $request->name));
            $subdomain = $baseSubdomain;
            $counter = 1;
            
            while (Masjid::where('subdomain', $subdomain)->exists()) {
                $subdomain = $baseSubdomain . $counter;
                $counter++;
            }
            
            // Generate verification code
            $verificationCode = strtoupper(substr(md5(uniqid()), 0, 8));
            
            $masjid = Masjid::create([
                'user_id' => $request->user_id,
                'name' => $request->name,
                'subdomain' => $subdomain,
                'full_address' => $request->full_address,
                'contact_person' => $request->contact_person,
                'phone' => $request->phone,
                'email' => $request->email,
                'capacity_per_day' => $request->capacity_per_day,
                'verification_code' => $verificationCode,
                'status' => 'pending'
            ]);
            
            // Create Ramadan days
            $ramadanDays = [];
            for ($day = 1; $day <= 30; $day++) {
                $ramadanDays[] = [
                    'masjid_id' => $masjid->id,
                    'day_number' => $day,
                    'date' => date('Y-m-d', strtotime("2026-02-27 +" . ($day-1) . " days")),
                    'status' => 'available'
                ];
            }
            
            RamadanDay::insert($ramadanDays);
            
            // Send email to masjid admin
            Mail::to($request->email)->send(new MasjidRegistrationMail($masjid));
            
            // Send notification to admin
            $adminEmail = 'siktyone@gmail.com';
            $adminPhone = '6285600014';
            
            Mail::to($adminEmail)->send(new AdminNotificationMail($masjid));
            
            // Send WhatsApp notification (using WhatsApp API)
            $this->sendWhatsAppNotification(
                $adminPhone,
                "📋 PENDAFTARAN MASJID BARU\n" .
                "Nama: {$masjid->name}\n" .
                "Subdomain: {$masjid->subdomain}\n" .
                "Alamat: {$masjid->full_address}\n" .
                "Kontak: {$masjid->contact_person} ({$masjid->phone})\n" .
                "Kode Verifikasi: {$verificationCode}\n" .
                "Segera verifikasi di dashboard admin."
            );
            
            DB::commit();
            
            return response()->json([
                'message' => 'Pendaftaran masjid berhasil. Menunggu verifikasi admin.',
                'masjid' => $masjid,
                'verification_code' => $verificationCode
            ], 201);
            
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'message' => 'Pendaftaran gagal',
                'error' => $e->getMessage()
            ], 500);
        }
    }
    
    private function sendWhatsAppNotification($phone, $message)
    {
        // Implement WhatsApp API integration here
        // Using Twilio, WhatsApp Business API, or other service
        $token = env('WHATSAPP_API_TOKEN');
        $url = "https://api.whatsapp.com/send?phone=" . $phone . "&text=" . urlencode($message);
        
        // For demo, we'll just log it
        \Log::info('WhatsApp Notification:', [
            'to' => $phone,
            'message' => $message,
            'url' => $url
        ]);
        
        return true;
    }
}
