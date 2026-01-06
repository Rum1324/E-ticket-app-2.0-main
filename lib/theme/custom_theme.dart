import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    color: Colors.blue,
    iconTheme: IconThemeData(color: Colors.white),
  ),
  colorScheme:
      ColorScheme.fromSeed(seedColor: const Color.fromRGBO(205, 213, 255, 1.0)),
  textTheme: GoogleFonts.notoSansJpTextTheme(
    const TextTheme(
      displayLarge: TextStyle(
          fontSize: 96, fontWeight: FontWeight.w300, color: Colors.black),
      displayMedium: TextStyle(
          fontSize: 60, fontWeight: FontWeight.w400, color: Colors.black),
      displaySmall: TextStyle(
          fontSize: 48, fontWeight: FontWeight.w400, color: Colors.black),
      headlineLarge: TextStyle(
          fontSize: 38, fontWeight: FontWeight.w400, color: Colors.black),
      headlineMedium: TextStyle(
          fontSize: 30, fontWeight: FontWeight.w400, color: Colors.black),
      headlineSmall: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black),
      bodyLarge: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w400, color: Colors.black87),
      bodyMedium: TextStyle(
          fontSize: 30, fontWeight: FontWeight.w400, color: Colors.black87),
      bodySmall: TextStyle(
          fontSize: 6, fontWeight: FontWeight.w400, color: Colors.black54),
      titleLarge: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w500, color: Colors.black),
      labelLarge: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white),
    ),
  ),
);
