// ============================== core/sd_theme.dart
// Sevgi Defteri tasarım sistemi — TEK KAYNAK.
// Renkler (Sd) ve yazı stilleri (T). Sabit renk yazma; hep Sd.* kullan.
// Fontlar google_fonts ile: Caveat · Patrick Hand · Special Elite.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Sd {
  static const paper     = Color(0xFFF4ECD8); // zemin
  static const paper2    = Color(0xFFEFE6CF);
  static const card      = Color(0xFFFFFDF5); // kart / polaroid
  static const kraft     = Color(0xFFECE0C6); // nav / segment
  static const edge      = Color(0xFFE6D7B6); // kart kenarı
  static const line      = Color(0xFFD8C39A); // kesikli ayraç
  static const line2     = Color(0xFFC9B48C);
  static const ink       = Color(0xFF4A3F35); // ana metin
  static const ink2      = Color(0xFF7A6A55); // ikincil
  static const ink3      = Color(0xFF9A8A70); // etiket / pasif
  static const terra     = Color(0xFFC2533F); // ANA AKSAN
  static const terraDeep = Color(0xFF8A3325); // kenar / gölge
  static const rose      = Color(0xFFE08AA0); // esma
  static const blue      = Color(0xFF7F97BD); // emin
  static const green     = Color(0xFF7C8F5B);
  static const err       = Color(0xFFB23A2E); // sil / hata
  static const tape      = Color(0x99FFDD80); // washi bant (%60)
  static const cream     = Color(0xFFFFF8EE); // terracotta üstü yazı
}

class T {
  static TextStyle get screenTitle => GoogleFonts.caveat(fontSize: 30, fontWeight: FontWeight.w700, color: Sd.ink, height: .9);
  static TextStyle get dialogTitle => GoogleFonts.caveat(fontSize: 23, fontWeight: FontWeight.w700, color: Sd.ink);
  static TextStyle get cardTitle   => GoogleFonts.caveat(fontSize: 20, fontWeight: FontWeight.w700, color: Sd.ink);
  static TextStyle get note        => GoogleFonts.caveat(fontSize: 17, fontWeight: FontWeight.w600, color: Sd.ink);
  static TextStyle get body        => GoogleFonts.patrickHand(fontSize: 15, color: Sd.ink);
  static TextStyle get hint        => GoogleFonts.patrickHand(fontSize: 13, color: Sd.ink2);
  static TextStyle get label       => GoogleFonts.specialElite(fontSize: 8.5, letterSpacing: 1, color: Sd.ink3);
  static TextStyle get stampNum    => GoogleFonts.specialElite(fontSize: 12, color: Sd.terra);
}
