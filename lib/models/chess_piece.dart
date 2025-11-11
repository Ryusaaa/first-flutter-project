import '../utils/constants.dart';

class ChessPiece {
  final PieceType type;
  final PieceColor color;
  bool hasMoved;

  ChessPiece({
    required this.type,
    required this.color,
    this.hasMoved = false,
  });

  // Unicode symbols untuk bidak catur
  String get symbol {
    const Map<String, String> pieces = {
      'white_king': '♔',
      'white_queen': '♕',
      'white_rook': '♖',
      'white_bishop': '♗',
      'white_knight': '♘',
      'white_pawn': '♙',
      'black_king': '♚',
      'black_queen': '♛',
      'black_rook': '♜',
      'black_bishop': '♝',
      'black_knight': '♞',
      'black_pawn': '♟',
    };

    String colorKey = color == PieceColor.white ? 'white' : 'black';
    String typeKey = type.toString().split('.').last;
    return pieces['${colorKey}_$typeKey'] ?? '';
  }

  ChessPiece copyWith({PieceType? type, PieceColor? color, bool? hasMoved}) {
    return ChessPiece(
      type: type ?? this.type,
      color: color ?? this.color,
      hasMoved: hasMoved ?? this.hasMoved,
    );
  }
}

class Position {
  final int row;
  final int col;

  Position(this.row, this.col);

  bool isValid() {
    return row >= 0 && row < 8 && col >= 0 && col < 8;
  }

  @override
  bool operator ==(Object other) {
    if (other is Position) {
      return row == other.row && col == other.col;
    }
    return false;
  }

  @override
  int get hashCode => row.hashCode ^ col.hashCode;

  @override
  String toString() => '($row, $col)';
}