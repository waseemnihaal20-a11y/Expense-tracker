import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Application text styles using Lexend font family
class AppTextStyles {
  // Headline Styles
  static TextStyle headline1(BuildContext context) => GoogleFonts.lexend(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle headline2(BuildContext context) => GoogleFonts.lexend(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle headline3(BuildContext context) => GoogleFonts.lexend(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle headline4(BuildContext context) => GoogleFonts.lexend(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle headline5(BuildContext context) => GoogleFonts.lexend(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle headline6(BuildContext context) => GoogleFonts.lexend(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onBackground,
      );

  // Body Styles
  static TextStyle bodyText1(BuildContext context) => GoogleFonts.lexend(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle bodyText2(BuildContext context) => GoogleFonts.lexend(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onBackground,
      );

  // Subtitle Styles
  static TextStyle subtitle1(BuildContext context) => GoogleFonts.lexend(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onBackground,
      );

  static TextStyle subtitle2(BuildContext context) => GoogleFonts.lexend(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
      );

  // Caption & Button
  static TextStyle caption(BuildContext context) => GoogleFonts.lexend(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
      );

  static TextStyle button(BuildContext context) => GoogleFonts.lexend(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: Theme.of(context).colorScheme.onPrimary,
      );
}
