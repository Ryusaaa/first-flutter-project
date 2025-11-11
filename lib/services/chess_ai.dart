import 'dart:math';
import '../models/chess_piece.dart';
import '../utils/constants.dart';
import '../utils/chess_rules.dart';

class Move {
  final Position from;
  final Position to;
  final double score;

  Move(this.from, this.to, {this.score = 0.0});
}

class ChessAI {
  final Difficulty difficulty;
  final Random _random = Random();

  // Piece values untuk evaluasi
  static const Map<PieceType, double> _pieceValues = {
    PieceType.pawn: 1.0,
    PieceType.knight: 3.0,
    PieceType.bishop: 3.0,
    PieceType.rook: 5.0,
    PieceType.queen: 9.0,
    PieceType.king: 100.0,
  };

  // Position bonus untuk piece positioning
  static const List<List<double>> _pawnPositionBonus = [
    [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
    [0.1, 0.1, 0.2, 0.3, 0.3, 0.2, 0.1, 0.1],
    [0.05, 0.05, 0.1, 0.25, 0.25, 0.1, 0.05, 0.05],
    [0.0, 0.0, 0.0, 0.2, 0.2, 0.0, 0.0, 0.0],
    [0.05, -0.05, -0.1, 0.0, 0.0, -0.1, -0.05, 0.05],
    [0.05, 0.1, 0.1, -0.2, -0.2, 0.1, 0.1, 0.05],
    [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
  ];

  ChessAI({required this.difficulty});

  int get _searchDepth {
    switch (difficulty) {
      case Difficulty.easy:
        return 1;
      case Difficulty.medium:
        return 2;
      case Difficulty.hard:
        return 3;
    }
  }

  Move? getBestMove(List<List<ChessPiece?>> board, PieceColor color) {
    List<Move> allMoves = _getAllPossibleMoves(board, color);
    
    if (allMoves.isEmpty) return null;

    // Easy mode: random move
    if (difficulty == Difficulty.easy && _random.nextDouble() < 0.3) {
      return allMoves[_random.nextInt(allMoves.length)];
    }

    // Evaluate all moves
    Move? bestMove;
    double bestScore = double.negativeInfinity;

    for (var move in allMoves) {
      final tempBoard = _makeMove(board, move);
      double score = _evaluateBoard(tempBoard, color);
      
      // Add minimax for harder difficulties
      if (difficulty != Difficulty.easy) {
        score = _minimax(
          tempBoard,
          _searchDepth - 1,
          false,
          color,
          double.negativeInfinity,
          double.infinity,
        );
      }

      // Add some randomness for medium difficulty
      if (difficulty == Difficulty.medium) {
        score += (_random.nextDouble() - 0.5) * 0.5;
      }

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  double _minimax(
    List<List<ChessPiece?>> board,
    int depth,
    bool isMaximizing,
    PieceColor aiColor,
    double alpha,
    double beta,
  ) {
    if (depth == 0) {
      return _evaluateBoard(board, aiColor);
    }

    PieceColor currentColor = isMaximizing
        ? aiColor
        : (aiColor == PieceColor.white ? PieceColor.black : PieceColor.white);

    List<Move> moves = _getAllPossibleMoves(board, currentColor);

    if (moves.isEmpty) {
      return _evaluateBoard(board, aiColor);
    }

    if (isMaximizing) {
      double maxEval = double.negativeInfinity;
      for (var move in moves) {
        final tempBoard = _makeMove(board, move);
        double eval = _minimax(tempBoard, depth - 1, false, aiColor, alpha, beta);
        maxEval = max(maxEval, eval);
        alpha = max(alpha, eval);
        if (beta <= alpha) break;
      }
      return maxEval;
    } else {
      double minEval = double.infinity;
      for (var move in moves) {
        final tempBoard = _makeMove(board, move);
        double eval = _minimax(tempBoard, depth - 1, true, aiColor, alpha, beta);
        minEval = min(minEval, eval);
        beta = min(beta, eval);
        if (beta <= alpha) break;
      }
      return minEval;
    }
  }

  List<Move> _getAllPossibleMoves(
    List<List<ChessPiece?>> board,
    PieceColor color,
  ) {
    List<Move> moves = [];

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final piece = board[row][col];
        if (piece != null && piece.color == color) {
          final position = Position(row, col);
          final possibleMoves = ChessRules.getPossibleMoves(board, position, piece);
          
          for (var targetPos in possibleMoves) {
            moves.add(Move(position, targetPos));
          }
        }
      }
    }

    return moves;
  }

  double _evaluateBoard(List<List<ChessPiece?>> board, PieceColor aiColor) {
    double score = 0.0;

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final piece = board[row][col];
        if (piece == null) continue;

        double pieceValue = _pieceValues[piece.type]!;
        
        // Add position bonus for pawns
        if (piece.type == PieceType.pawn) {
          int evalRow = piece.color == PieceColor.white ? row : 7 - row;
          pieceValue += _pawnPositionBonus[evalRow][col];
        }

        // Control of center
        if ((row == 3 || row == 4) && (col == 3 || col == 4)) {
          pieceValue += 0.3;
        }

        // Add or subtract based on color
        if (piece.color == aiColor) {
          score += pieceValue;
        } else {
          score -= pieceValue;
        }
      }
    }

    // Check for check/checkmate
    if (ChessRules.isCheckmate(board, aiColor)) {
      score -= 1000;
    }
    
    PieceColor opponentColor =
        aiColor == PieceColor.white ? PieceColor.black : PieceColor.white;
    if (ChessRules.isCheckmate(board, opponentColor)) {
      score += 1000;
    }

    return score;
  }

  List<List<ChessPiece?>> _makeMove(
    List<List<ChessPiece?>> board,
    Move move,
  ) {
    List<List<ChessPiece?>> newBoard = List.generate(
      8,
      (row) => List.generate(8, (col) => board[row][col]),
    );

    final piece = newBoard[move.from.row][move.from.col];
    if (piece != null) {
      newBoard[move.to.row][move.to.col] = piece.copyWith(hasMoved: true);
      newBoard[move.from.row][move.from.col] = null;
    }

    return newBoard;
  }
}