import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colores principales de la marca (inspirados en el logo de Sittara)
  static const Color _primaryColor = Color(0xFF1A237E); // Un azul índigo oscuro y sofisticado
  static const Color _secondaryColor = Color(0xFFF06292); // Un rosa vibrante pero elegante
  static const Color _accentColor = Color(0xFFFFAB40); // Un ámbar para llamadas a la acción
  
  // Colores de UI
  static const Color _backgroundColor = Color(0xFFF5F5F5); // Un gris muy claro para el fondo
  static const Color _surfaceColor = Colors.white; // Para tarjetas y superficies
  static const Color _textColor = Color(0xFF333333); // Un gris oscuro para el texto
  static const Color _errorColor = Color(0xFFD32F2F);

  // Definición del tema claro
  static ThemeData get lightTheme {
    final textTheme = _getTextTheme(GoogleFonts.latoTextTheme());

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // Esquema de colores
      colorScheme: const ColorScheme(
        primary: _primaryColor,
        secondary: _secondaryColor,
        surface: _surfaceColor,
        background: _backgroundColor,
        error: _errorColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _textColor,
        onBackground: _textColor,
        onError: Colors.white,
        brightness: Brightness.light,
        tertiary: _accentColor,
      ),

      // Tipografía
      textTheme: textTheme,
      
      // Tema para componentes específicos
      appBarTheme: AppBarTheme(
        backgroundColor: _surfaceColor,
        elevation: 1,
        scrolledUnderElevation: 2,
        iconTheme: const IconThemeData(color: _primaryColor),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: _primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          )
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _primaryColor,
          side: const BorderSide(color: _primaryColor, width: 2),
           shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
           textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          )
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1), // Subtle grey border
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: _primaryColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder( // Ensure enabled border is also subtle
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(color: _textColor.withOpacity(0.7)),
      ),
      
      cardTheme: CardThemeData(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        color: _surfaceColor,
      ),
      
    );
  }

  // Método privado para configurar la tipografía
  static TextTheme _getTextTheme(TextTheme base) {
    // Usar Montserrat para títulos y Lato para cuerpo de texto
    return base.copyWith(
      displayLarge: GoogleFonts.montserrat(textStyle: base.displayLarge, fontWeight: FontWeight.bold, color: _textColor),
      displayMedium: GoogleFonts.montserrat(textStyle: base.displayMedium, fontWeight: FontWeight.bold, color: _textColor),
      displaySmall: GoogleFonts.montserrat(textStyle: base.displaySmall, fontWeight: FontWeight.bold, color: _textColor),
      
      headlineLarge: GoogleFonts.montserrat(textStyle: base.headlineLarge, fontWeight: FontWeight.bold, color: _textColor),
      headlineMedium: GoogleFonts.montserrat(textStyle: base.headlineMedium, fontWeight: FontWeight.bold, color: _textColor),
      headlineSmall: GoogleFonts.montserrat(textStyle: base.headlineSmall, fontWeight: FontWeight.bold, color: _textColor),

      titleLarge: GoogleFonts.montserrat(textStyle: base.titleLarge, fontWeight: FontWeight.w600, color: _textColor),
      titleMedium: GoogleFonts.lato(textStyle: base.titleMedium, fontWeight: FontWeight.w600, color: _textColor),
      titleSmall: GoogleFonts.lato(textStyle: base.titleSmall, fontWeight: FontWeight.w500, color: _textColor),
      
      bodyLarge: GoogleFonts.lato(textStyle: base.bodyLarge),
      bodyMedium: GoogleFonts.lato(textStyle: base.bodyMedium),
      bodySmall: GoogleFonts.lato(textStyle: base.bodySmall),

      labelLarge: GoogleFonts.lato(textStyle: base.labelLarge, fontWeight: FontWeight.w600),
      labelMedium: GoogleFonts.lato(textStyle: base.labelMedium),
      labelSmall: GoogleFonts.lato(textStyle: base.labelSmall),
    );
  }
}
