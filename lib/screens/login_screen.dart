import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart'; // Nanti kita buat file ini

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  void _handleLogin() async {
    // 1. Validasi Input Kosong
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Email dan Password wajib diisi")));
      return;
    }

    setState(() => _loading = true);

    // 2. Tembak API Login
    final res = await ApiService.login(_emailCtrl.text, _passCtrl.text);

    setState(() => _loading = false);

    // 3. Cek Hasil
    if (res['success'] == true || res['token'] != null) {
      // Login Sukses! Simpan Token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', res['token'] ?? res['access_token']);
      
      // Simpan Nama User (jika ada di respon)
      if (res['user'] != null) {
        await prefs.setString('user_name', res['user']['name']);
      }

      // Pindah ke Dashboard
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
    } else {
      // Login Gagal
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['message'] ?? 'Login Gagal. Cek Email/Password.'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo / Icon
              Icon(Icons.rocket_launch_rounded, size: 80, color: AppTheme.neonBlue),
              SizedBox(height: 20),
              
              Text("Kampus App", style: AppTheme.titleStyle),
              Text("Masuk untuk mengelola data", style: AppTheme.bodyStyle),
              
              SizedBox(height: 40),

              // Input Email
              TextField(
                controller: _emailCtrl,
                style: TextStyle(color: Colors.white),
                decoration: AppTheme.inputDecoration("Email Address").copyWith(
                  prefixIcon: Icon(Icons.email_outlined, color: AppTheme.textGrey),
                ),
              ),
              
              SizedBox(height: 16),

              // Input Password
              TextField(
                controller: _passCtrl,
                obscureText: _obscurePassword,
                style: TextStyle(color: Colors.white),
                decoration: AppTheme.inputDecoration("Password").copyWith(
                  prefixIcon: Icon(Icons.lock_outline, color: AppTheme.textGrey),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off, color: AppTheme.textGrey),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),

              SizedBox(height: 30),

              // Tombol Login
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.neonBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading 
                    ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text("MASUK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}