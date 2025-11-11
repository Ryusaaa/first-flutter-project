import 'package:flutter/material.dart';
import '../models/chess_piece.dart';
import '../utils/constants.dart';

class CapturedPiecesWidget extends StatelessWidget {
  final List<ChessPiece> whiteCaptured;
  final List<ChessPiece> blackCaptured;

  const CapturedPiecesWidget({
    super.key,
    required this.whiteCaptured,
    required this.blackCaptured,
  });

  int _calculateMaterialAdvantage() {
    int whiteValue = 0;
    int blackValue = 0;

    for (var piece in whiteCaptured) {
      blackValue += _getPieceValue(piece.type);
    }

    for (var piece in blackCaptured) {
      whiteValue += _getPieceValue(piece.type);
    }

    return whiteValue - blackValue;
  }

  int _getPieceValue(PieceType type) {
    switch (type) {
      case PieceType.pawn:
        return 1;
      case PieceType.knight:
      case PieceType.bishop:
        return 3;
      case PieceType.rook:
        return 5;
      case PieceType.queen:
        return 9;
      case PieceType.king:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final materialAdvantage = _calculateMaterialAdvantage();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ChessConstants.secondaryBackground,
        borderRadius: ChessConstants.buttonRadius,
        boxShadow: ChessConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              const Text(
                '⚔️',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'Captured Pieces',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (materialAdvantage != 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: materialAdvantage > 0
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: materialAdvantage > 0
                          ? Colors.green.withOpacity(0.3)
                          : Colors.red.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '${materialAdvantage > 0 ? "+" : ""}$materialAdvantage',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: materialAdvantage > 0
                          ? Colors.green[700]
                          : Colors.red[700],
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 12),

          // White's captured pieces (pieces taken by Black)
          _buildCapturedRow(
            '♔ White',
            whiteCaptured,
            Colors.white,
          ),

          const SizedBox(height: 8),

          // Black's captured pieces (pieces taken by White)
          _buildCapturedRow(
            '♚ Black',
            blackCaptured,
            Colors.black87,
          ),
        ],
      ),
    );
  }

  Widget _buildCapturedRow(
    String label,
    List<ChessPiece> pieces,
    Color labelColor,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ),
        Expanded(
          child: pieces.isEmpty
              ? Text(
                  'None',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                  ),
                )
              : Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: pieces.map((piece) {
                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        piece.symbol,
                        style: const TextStyle(fontSize: 16),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

// Widget untuk menampilkan statistics game
class GameStatisticsWidget extends StatelessWidget {
  final int totalMoves;
  final Duration gameDuration;
  final int whiteMoves;
  final int blackMoves;

  const GameStatisticsWidget({
    super.key,
    required this.totalMoves,
    required this.gameDuration,
    required this.whiteMoves,
    required this.blackMoves,
  });

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ChessConstants.secondaryBackground,
        borderRadius: ChessConstants.buttonRadius,
        boxShadow: ChessConstants.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                icon: Icons.timer_outlined,
                label: 'Time',
                value: _formatDuration(gameDuration),
              ),
              _StatItem(
                icon: Icons.swap_horiz,
                label: 'Moves',
                value: totalMoves.toString(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                icon: Icons.circle_outlined,
                label: 'White',
                value: whiteMoves.toString(),
                color: Colors.grey[700],
              ),
              _StatItem(
                icon: Icons.circle,
                label: 'Black',
                value: blackMoves.toString(),
                color: Colors.grey[700],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20,
          color: color ?? ChessConstants.accentColor,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color ?? ChessConstants.accentColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}