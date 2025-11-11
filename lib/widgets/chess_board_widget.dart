import 'package:flutter/material.dart';
import '../models/chess_piece.dart';
import '../utils/constants.dart';
import 'piece_widget.dart';

class ChessBoardWidget extends StatelessWidget {
  final List<List<ChessPiece?>> board;
  final Position? selectedPosition;
  final List<Position> possibleMoves;
  final Function(int row, int col) onSquareTapped;
  final double size;

  const ChessBoardWidget({
    super.key,
    required this.board,
    required this.selectedPosition,
    required this.possibleMoves,
    required this.onSquareTapped,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final squareSize = size / 8;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ChessConstants.secondaryBackground,
        borderRadius: ChessConstants.cardRadius,
        boxShadow: ChessConstants.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: ChessConstants.cardRadius,
        child: Column(
          children: List.generate(8, (row) {
            return Row(
              children: List.generate(8, (col) {
                final isLightSquare = (row + col) % 2 == 0;
                final position = Position(row, col);
                final piece = board[row][col];
                final isSelected = selectedPosition == position;
                final isPossibleMove = possibleMoves.contains(position);

                return GestureDetector(
                  onTap: () => onSquareTapped(row, col),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: squareSize,
                    height: squareSize,
                    decoration: BoxDecoration(
                      color: _getSquareColor(
                        isLightSquare,
                        isSelected,
                        isPossibleMove,
                      ),
                      border: isSelected
                          ? Border.all(
                              color: ChessConstants.accentColor,
                              width: 3,
                            )
                          : null,
                    ),
                    child: Stack(
                      children: [
                        // Coordinate labels
                        if (col == 0)
                          Positioned(
                            left: 4,
                            top: 4,
                            child: Text(
                              '${8 - row}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isLightSquare
                                    ? ChessConstants.darkSquare
                                    : ChessConstants.lightSquare,
                              ),
                            ),
                          ),
                        if (row == 7)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Text(
                              String.fromCharCode(97 + col), // a-h
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isLightSquare
                                    ? ChessConstants.darkSquare
                                    : ChessConstants.lightSquare,
                              ),
                            ),
                          ),
                        
                        // Piece or move indicator
                        Center(
                          child: piece != null
                              ? PieceWidget(
                                  piece: piece,
                                  size: squareSize * 0.7,
                                  isSelected: isSelected,
                                )
                              : isPossibleMove
                                  ? _buildMoveIndicator(squareSize)
                                  : null,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          }),
        ),
      ),
    );
  }

  Color _getSquareColor(
    bool isLightSquare,
    bool isSelected,
    bool isPossibleMove,
  ) {
    if (isSelected) {
      return ChessConstants.selectedSquare;
    }
    if (isPossibleMove) {
      return ChessConstants.possibleMoveSquare.withOpacity(0.6);
    }
    return isLightSquare
        ? ChessConstants.lightSquare
        : ChessConstants.darkSquare;
  }

  Widget _buildMoveIndicator(double squareSize) {
    return Container(
      width: squareSize * 0.3,
      height: squareSize * 0.3,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}