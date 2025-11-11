import 'package:flutter/material.dart';

class ChessConstants {
  // Warna tema iOS/MacOS style
  static const Color primaryBackground = Color(0xFFF5F5F7);
  static const Color secondaryBackground = Color(0xFFFFFFFF);
  static const Color accentColor = Color(0xFF007AFF);
  static const Color darkSquare = Color(0xFFB58863);
  static const Color lightSquare = Color(0xFFF0D9B5);
  static const Color selectedSquare = Color(0xFF7FC97F);
  static const Color possibleMoveSquare = Color(0xFFADD8E6);
  
  // Shadows & Effects
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];
  
  // Border Radius
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(16));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(12));
  
  // Padding
  static const EdgeInsets screenPadding = EdgeInsets.all(20);
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
}

// Piece Type Enum
enum PieceType { pawn, knight, bishop, rook, queen, king }

// Piece Color Enum
enum PieceColor { white, black }

// Game Difficulty
enum Difficulty { easy, medium, hard }