import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/constants.dart';
import 'chess_game_screen.dart';

class GameMenuScreen extends StatefulWidget {
  const GameMenuScreen({super.key});

  @override
  State<GameMenuScreen> createState() => _GameMenuScreenState();
}

class _GameMenuScreenState extends State<GameMenuScreen> {
  Difficulty selectedDifficulty = Difficulty.medium;
  PieceColor playerColor = PieceColor.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChessConstants.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: ChessConstants.screenPadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              const Text(
                '♟️ Chess Master',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Play against AI',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 60),

              // Settings Card
              Container(
                decoration: BoxDecoration(
                  color: ChessConstants.secondaryBackground,
                  borderRadius: ChessConstants.cardRadius,
                  boxShadow: ChessConstants.cardShadow,
                ),
                padding: ChessConstants.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Difficulty Selection
                    const Text(
                      'Difficulty',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CupertinoSegmentedControl<Difficulty>(
                      children: const {
                        Difficulty.easy: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Text('Easy'),
                        ),
                        Difficulty.medium: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Text('Medium'),
                        ),
                        Difficulty.hard: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Text('Hard'),
                        ),
                      },
                      onValueChanged: (Difficulty value) {
                        setState(() {
                          selectedDifficulty = value;
                        });
                      },
                      groupValue: selectedDifficulty,
                      selectedColor: ChessConstants.accentColor,
                    ),
                    const SizedBox(height: 24),

                    // Color Selection
                    const Text(
                      'Your Color',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ColorOption(
                            label: 'White',
                            icon: '♔',
                            isSelected: playerColor == PieceColor.white,
                            onTap: () {
                              setState(() {
                                playerColor = PieceColor.white;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ColorOption(
                            label: 'Black',
                            icon: '♚',
                            isSelected: playerColor == PieceColor.black,
                            onTap: () {
                              setState(() {
                                playerColor = PieceColor.black;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Start Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) => ChessGameScreen(
                          difficulty: selectedDifficulty,
                          playerColor: playerColor,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ChessConstants.accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: ChessConstants.buttonRadius,
                    ),
                  ),
                  child: const Text(
                    'Start Game',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  final String label;
  final String icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? ChessConstants.accentColor.withOpacity(0.1)
              : Colors.grey[100],
          borderRadius: ChessConstants.buttonRadius,
          border: Border.all(
            color: isSelected ? ChessConstants.accentColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? ChessConstants.accentColor : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}