import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- PALET WARNA (HIJAU ELEGAN) ---
  
  static const Color darkBg = Color(0xFF064E3B); // Hijau Botol Gelap (Background)
  static const Color cardBg = Color(0xFF065F46); // Hijau Sedikit Terang
  
  static const Color neonBlue = Color(0xFF34D399); // Jadi Hijau Muda Neon (Tombol)
  static const Color neonPink = Color(0xFFF59E0B); // Jadi Kuning Emas (Aksen)
  
  static const Color textWhite = Color(0xFFECFDF5); // Putih Kehijauan
  static const Color textGrey = Color(0xFFA7F3D0);  // Hijau Pucat
  
  static const Color borderColor = Color(0xFF047857);

  // --- FONT STYLES ---
  static TextStyle get titleStyle => GoogleFonts.poppins( // Ganti font jadi Poppins biar beda
    fontSize: 24, fontWeight: FontWeight.bold, color: textWhite
  );

  static TextStyle get bodyStyle => GoogleFonts.poppins(
    fontSize: 14, color: textGrey
  );

  // --- INPUT DECORATION ---
  static InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: textGrey),
      filled: true,
      fillColor: Color(0xFF022C22), // Input sangat gelap
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: neonBlue, width: 2),
      ),
    );
  }
}