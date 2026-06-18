import "package:flutter/material.dart";
import "package:flutter_dotenv/flutter_dotenv.dart";
import "package:google_fonts/google_fonts.dart";

class AppColors {
  static const background = Color(0xFFF8F7F4);
  static const surface = Colors.white;
  static const primary = Color(0xFF5B4FCF);
  static const primaryLight = Color(0xFFEEECFB);
  static const accent = Color(0xFFFF8C42);
  static const textDark = Color(0xFF1A1A2E);
  static const textMedium = Color(0xFF6B7280);
  static const textLight = Color(0xFF9CA3AF);
  static const sketchBg = Color.fromARGB(202, 0, 0, 0);
}

class AppTextStyles {
  // Heading
  static TextStyle heading1 = GoogleFonts.poppins(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    color: Colors.black,
  );

  static TextStyle heading2 = GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: Colors.black87,
  );

  // Body
  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.normal,
    height: 1.5,
    color: Colors.black87,
  );

  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    height: 1.4,
    color: Colors.black87,
  );

  // Caption
  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: Colors.black54,
  );
}

class AppConstant {
  // Batas save image
  static const int maxDrawing = 8;

  // Cloudinary
  static String get cloudinaryName => dotenv.env["CLOUDINARY_CLOUD_NAME"] ?? "";
  static String get cloudinaryUploadPreset =>
      dotenv.env["CLOUDINARY_CLOUD_UPLOAD_PRESET"] ?? "";
}
