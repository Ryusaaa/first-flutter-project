import '../models/chess_piece.dart';
import '../utils/constants.dart';

class ChessRules {
  // Inisialisasi papan catur
  static List<List<ChessPiece?>> initializeBoard() {
    List<List<ChessPiece?>> board = List.generate(
      8,
      (row) => List.generate(8, (col) => null),
    );

    // Pawn
    for (int i = 0; i < 8; i++) {
      board[1][i] = ChessPiece(type: PieceType.pawn, color: PieceColor.black);
      board[6][i] = ChessPiece(type: PieceType.pawn, color: PieceColor.white);
    }

    // Rooks
    board[0][0] = ChessPiece(type: PieceType.rook, color: PieceColor.black);
    board[0][7] = ChessPiece(type: PieceType.rook, color: PieceColor.black);
    board[7][0] = ChessPiece(type: PieceType.rook, color: PieceColor.white);
    board[7][7] = ChessPiece(type: PieceType.rook, color: PieceColor.white);

    // Knights
    board[0][1] = ChessPiece(type: PieceType.knight, color: PieceColor.black);
    board[0][6] = ChessPiece(type: PieceType.knight, color: PieceColor.black);
    board[7][1] = ChessPiece(type: PieceType.knight, color: PieceColor.white);
    board[7][6] = ChessPiece(type: PieceType.knight, color: PieceColor.white);

    // Bishops
    board[0][2] = ChessPiece(type: PieceType.bishop, color: PieceColor.black);
    board[0][5] = ChessPiece(type: PieceType.bishop, color: PieceColor.black);
    board[7][2] = ChessPiece(type: PieceType.bishop, color: PieceColor.white);
    board[7][5] = ChessPiece(type: PieceType.bishop, color: PieceColor.white);

    // Queens
    board[0][3] = ChessPiece(type: PieceType.queen, color: PieceColor.black);
    board[7][3] = ChessPiece(type: PieceType.queen, color: PieceColor.white);

    // Kings
    board[0][4] = ChessPiece(type: PieceType.king, color: PieceColor.black);
    board[7][4] = ChessPiece(type: PieceType.king, color: PieceColor.white);

    return board;
  }

  // Dapatkan semua gerakan yang mungkin untuk sebuah piece
  static List<Position> getPossibleMoves(
    List<List<ChessPiece?>> board,
    Position position,
    ChessPiece piece,
  ) {
    List<Position> moves = [];

    switch (piece.type) {
      case PieceType.pawn:
        moves = _getPawnMoves(board, position, piece);
        break;
      case PieceType.knight:
        moves = _getKnightMoves(board, position, piece);
        break;
      case PieceType.bishop:
        moves = _getBishopMoves(board, position, piece);
        break;
      case PieceType.rook:
        moves = _getRookMoves(board, position, piece);
        break;
      case PieceType.queen:
        moves = _getQueenMoves(board, position, piece);
        break;
      case PieceType.king:
        moves = _getKingMoves(board, position, piece);
        break;
    }

    return moves;
  }

  static List<Position> _getPawnMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
  ) {
    List<Position> moves = [];
    int direction = piece.color == PieceColor.white ? -1 : 1;

    // Move forward
    Position forward = Position(pos.row + direction, pos.col);
    if (forward.isValid() && board[forward.row][forward.col] == null) {
      moves.add(forward);

      // Double move from starting position
      if (!piece.hasMoved) {
        Position doubleForward = Position(pos.row + (direction * 2), pos.col);
        if (doubleForward.isValid() &&
            board[doubleForward.row][doubleForward.col] == null) {
          moves.add(doubleForward);
        }
      }
    }

    // Capture diagonally
    for (int dc in [-1, 1]) {
      Position capture = Position(pos.row + direction, pos.col + dc);
      if (capture.isValid()) {
        final target = board[capture.row][capture.col];
        if (target != null && target.color != piece.color) {
          moves.add(capture);
        }
      }
    }

    return moves;
  }

  static List<Position> _getKnightMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
  ) {
    List<Position> moves = [];
    final knightMoves = [
      [-2, -1], [-2, 1], [-1, -2], [-1, 2],
      [1, -2], [1, 2], [2, -1], [2, 1],
    ];

    for (var move in knightMoves) {
      Position newPos = Position(pos.row + move[0], pos.col + move[1]);
      if (newPos.isValid()) {
        final target = board[newPos.row][newPos.col];
        if (target == null || target.color != piece.color) {
          moves.add(newPos);
        }
      }
    }

    return moves;
  }

  static List<Position> _getBishopMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
  ) {
    return _getLinearMoves(board, pos, piece, [
      [-1, -1], [-1, 1], [1, -1], [1, 1],
    ]);
  }

  static List<Position> _getRookMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
  ) {
    return _getLinearMoves(board, pos, piece, [
      [-1, 0], [1, 0], [0, -1], [0, 1],
    ]);
  }

  static List<Position> _getQueenMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
  ) {
    return _getLinearMoves(board, pos, piece, [
      [-1, -1], [-1, 0], [-1, 1],
      [0, -1], [0, 1],
      [1, -1], [1, 0], [1, 1],
    ]);
  }

  static List<Position> _getKingMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
  ) {
    List<Position> moves = [];
    final kingMoves = [
      [-1, -1], [-1, 0], [-1, 1],
      [0, -1], [0, 1],
      [1, -1], [1, 0], [1, 1],
    ];

    for (var move in kingMoves) {
      Position newPos = Position(pos.row + move[0], pos.col + move[1]);
      if (newPos.isValid()) {
        final target = board[newPos.row][newPos.col];
        if (target == null || target.color != piece.color) {
          moves.add(newPos);
        }
      }
    }

    return moves;
  }

  static List<Position> _getLinearMoves(
    List<List<ChessPiece?>> board,
    Position pos,
    ChessPiece piece,
    List<List<int>> directions,
  ) {
    List<Position> moves = [];

    for (var dir in directions) {
      int row = pos.row + dir[0];
      int col = pos.col + dir[1];

      while (row >= 0 && row < 8 && col >= 0 && col < 8) {
        final target = board[row][col];
        if (target == null) {
          moves.add(Position(row, col));
        } else {
          if (target.color != piece.color) {
            moves.add(Position(row, col));
          }
          break;
        }
        row += dir[0];
        col += dir[1];
      }
    }

    return moves;
  }

  // Check if king is in check
  static bool isInCheck(
    List<List<ChessPiece?>> board,
    PieceColor kingColor,
  ) {
    // Find king position
    Position? kingPos;
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final piece = board[row][col];
        if (piece != null &&
            piece.type == PieceType.king &&
            piece.color == kingColor) {
          kingPos = Position(row, col);
          break;
        }
      }
      if (kingPos != null) break;
    }

    if (kingPos == null) return false;

    // Check if any opponent piece can attack the king
    PieceColor opponentColor =
        kingColor == PieceColor.white ? PieceColor.black : PieceColor.white;

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final piece = board[row][col];
        if (piece != null && piece.color == opponentColor) {
          final moves = getPossibleMoves(board, Position(row, col), piece);
          if (moves.contains(kingPos)) {
            return true;
          }
        }
      }
    }

    return false;
  }

  // Check if it's checkmate
  static bool isCheckmate(
    List<List<ChessPiece?>> board,
    PieceColor kingColor,
  ) {
    if (!isInCheck(board, kingColor)) return false;

    // Try all possible moves to see if king can escape
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final piece = board[row][col];
        if (piece != null && piece.color == kingColor) {
          final moves = getPossibleMoves(board, Position(row, col), piece);
          
          for (var move in moves) {
            // Simulate the move
            final tempBoard = _copyBoard(board);
            tempBoard[move.row][move.col] = tempBoard[row][col];
            tempBoard[row][col] = null;

            if (!isInCheck(tempBoard, kingColor)) {
              return false; // Found a move that escapes check
            }
          }
        }
      }
    }

    return true; // No moves can escape check
  }

  static List<List<ChessPiece?>> _copyBoard(List<List<ChessPiece?>> board) {
    return List.generate(
      8,
      (row) => List.generate(
        8,
        (col) => board[row][col],
      ),
    );
  }
}