import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/constants.dart';
import '../models/chess_piece.dart';
import '../services/chess_ai.dart';
import '../utils/chess_rules.dart';
import '../widgets/chess_board_widget.dart';
import '../widgets/game_controls.dart';
import '../widgets/piece_widget.dart';

class ChessGameScreen extends StatefulWidget {
  final Difficulty difficulty;
  final PieceColor playerColor;

  const ChessGameScreen({
    super.key,
    required this.difficulty,
    required this.playerColor,
  });

  @override
  State<ChessGameScreen> createState() => _ChessGameScreenState();
}

class _ChessGameScreenState extends State<ChessGameScreen>
    with SingleTickerProviderStateMixin {
  late List<List<ChessPiece?>> board;
  late ChessAI chessAI;
  Position? selectedPosition;
  List<Position> possibleMoves = [];
  PieceColor currentTurn = PieceColor.white;
  String? gameStatus;
  bool isThinking = false;
  List<String> moveHistory = [];
  
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    board = ChessRules.initializeBoard();
    chessAI = ChessAI(difficulty: widget.difficulty);
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    // Jika player adalah hitam, AI bergerak duluan
    if (widget.playerColor == PieceColor.black) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _makeAIMove();
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onSquareTapped(int row, int col) {
    if (isThinking || currentTurn != widget.playerColor || gameStatus != null) {
      return;
    }

    final piece = board[row][col];
    final tappedPosition = Position(row, col);

    // Jika ada bidak yang dipilih dan tap pada possible move
    if (selectedPosition != null &&
        possibleMoves.any((p) => p.row == row && p.col == col)) {
      _movePiece(selectedPosition!, tappedPosition);
      return;
    }

    // Pilih bidak baru
    if (piece != null && piece.color == currentTurn) {
      setState(() {
        selectedPosition = tappedPosition;
        possibleMoves = ChessRules.getPossibleMoves(
          board,
          tappedPosition,
          piece,
        );
      });
      _animationController.forward().then((_) => _animationController.reverse());
    } else {
      setState(() {
        selectedPosition = null;
        possibleMoves = [];
      });
    }
  }

  void _movePiece(Position from, Position to) {
    final piece = board[from.row][from.col]!;
    final capturedPiece = board[to.row][to.col];
    
    // Add to move history
    String moveNotation = _getMoveNotation(piece, from, to, capturedPiece);
    
    setState(() {
      board[to.row][to.col] = piece.copyWith(hasMoved: true);
      board[from.row][from.col] = null;
      selectedPosition = null;
      possibleMoves = [];
      currentTurn =
          currentTurn == PieceColor.white ? PieceColor.black : PieceColor.white;
      moveHistory.add(moveNotation);
    });

    // Check game over
    if (ChessRules.isCheckmate(board, currentTurn)) {
      setState(() {
        gameStatus = currentTurn == PieceColor.white
            ? '🎉 Black Wins!'
            : '🎉 White Wins!';
      });
      Future.delayed(const Duration(milliseconds: 500), _showGameOverDialog);
      return;
    }

    // Check for check
    if (ChessRules.isInCheck(board, currentTurn)) {
      setState(() {
        gameStatus = 'Check!';
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            gameStatus = null;
          });
        }
      });
    }

    // AI turn
    if (currentTurn != widget.playerColor) {
      _makeAIMove();
    }
  }

  String _getMoveNotation(
    ChessPiece piece,
    Position from,
    Position to,
    ChessPiece? captured,
  ) {
    String pieceSymbol = piece.symbol;
    String fromCol = String.fromCharCode(97 + from.col);
    String fromRow = '${8 - from.row}';
    String toCol = String.fromCharCode(97 + to.col);
    String toRow = '${8 - to.row}';
    String capture = captured != null ? 'x' : '-';
    
    return '$pieceSymbol $fromCol$fromRow$capture$toCol$toRow';
  }

  Future<void> _makeAIMove() async {
    setState(() => isThinking = true);
    
    await Future.delayed(const Duration(milliseconds: 800));
    
    final aiMove = chessAI.getBestMove(board, currentTurn);
    
    if (aiMove != null) {
      final piece = board[aiMove.from.row][aiMove.from.col]!;
      final capturedPiece = board[aiMove.to.row][aiMove.to.col];
      String moveNotation = _getMoveNotation(
        piece,
        aiMove.from,
        aiMove.to,
        capturedPiece,
      );
      
      setState(() {
        board[aiMove.to.row][aiMove.to.col] = piece.copyWith(hasMoved: true);
        board[aiMove.from.row][aiMove.from.col] = null;
        currentTurn = currentTurn == PieceColor.white
            ? PieceColor.black
            : PieceColor.white;
        isThinking = false;
        moveHistory.add(moveNotation);
      });

      if (ChessRules.isCheckmate(board, currentTurn)) {
        setState(() {
          gameStatus = '🤖 AI Wins!';
        });
        Future.delayed(const Duration(milliseconds: 500), _showGameOverDialog);
      } else if (ChessRules.isInCheck(board, currentTurn)) {
        setState(() {
          gameStatus = 'Check!';
        });
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              gameStatus = null;
            });
          }
        });
      }
    } else {
      setState(() => isThinking = false);
    }
  }

  void _resetGame() {
    setState(() {
      board = ChessRules.initializeBoard();
      currentTurn = PieceColor.white;
      gameStatus = null;
      selectedPosition = null;
      possibleMoves = [];
      moveHistory.clear();
      if (widget.playerColor == PieceColor.black) {
        _makeAIMove();
      }
    });
  }

  void _showGameOverDialog() {
    showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CupertinoAlertDialog(
        title: Text(gameStatus ?? 'Game Over'),
        content: const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('Would you like to play again?'),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('New Game'),
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Back to Menu'),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final boardSize = screenWidth - 40;

    return Scaffold(
      backgroundColor: ChessConstants.primaryBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          '♟️ Chess Master',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Game Controls
              GameControls(
                currentTurn: currentTurn,
                isThinking: isThinking,
                statusMessage: gameStatus,
                onReset: () {
                  showCupertinoDialog(
                    context: context,
                    builder: (context) => CupertinoAlertDialog(
                      title: const Text('Reset Game'),
                      content: const Text(
                        'Are you sure you want to start a new game?',
                      ),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('Cancel'),
                          onPressed: () => Navigator.pop(context),
                        ),
                        CupertinoDialogAction(
                          isDestructiveAction: true,
                          child: const Text('Reset'),
                          onPressed: () {
                            Navigator.pop(context);
                            _resetGame();
                          },
                        ),
                      ],
                    ),
                  );
                },
                onBack: () => Navigator.pop(context),
              ),
              
              const SizedBox(height: 20),

              // Chess Board
              ChessBoardWidget(
                board: board,
                selectedPosition: selectedPosition,
                possibleMoves: possibleMoves,
                onSquareTapped: _onSquareTapped,
                size: boardSize,
              ),

              const SizedBox(height: 20),

              // Difficulty Indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ChessConstants.secondaryBackground,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: ChessConstants.cardShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.game_controller,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Difficulty: ${widget.difficulty.toString().split('.').last}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• Playing as ${widget.playerColor == PieceColor.white ? "White ♔" : "Black ♚"}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}