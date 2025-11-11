import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../utils/constants.dart';

class GameControls extends StatelessWidget {
  final PieceColor currentTurn;
  final bool isThinking;
  final VoidCallback onReset;
  final VoidCallback onBack;
  final String? statusMessage;

  const GameControls({
    super.key,
    required this.currentTurn,
    required this.isThinking,
    required this.onReset,
    required this.onBack,
    this.statusMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ChessConstants.secondaryBackground,
        borderRadius: ChessConstants.cardRadius,
        boxShadow: ChessConstants.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status Indicator
          _buildStatusIndicator(),
          
          const SizedBox(height: 16),
          
          // Control Buttons
          Row(
            children: [
              Expanded(
                child: _ControlButton(
                  icon: CupertinoIcons.arrow_left,
                  label: 'Back',
                  onPressed: onBack,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ControlButton(
                  icon: CupertinoIcons.refresh,
                  label: 'Reset',
                  onPressed: onReset,
                  color: ChessConstants.accentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isThinking
            ? Colors.orange.withOpacity(0.1)
            : ChessConstants.accentColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isThinking
              ? Colors.orange.withOpacity(0.3)
              : ChessConstants.accentColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isThinking) ...[
            const SizedBox(
              width: 20,
              height: 20,
              child: CupertinoActivityIndicator(radius: 8),
            ),
            const SizedBox(width: 12),
            const Text(
              'AI is thinking...',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.orange,
              ),
            ),
          ] else ...[
            Text(
              currentTurn == PieceColor.white ? '♔' : '♚',
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 8),
            Text(
              statusMessage ?? 
                  '${currentTurn == PieceColor.white ? "White" : "Black"}\'s turn',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ChessConstants.accentColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Bonus: Move History Widget
class MoveHistoryWidget extends StatelessWidget {
  final List<String> moves;
  final ScrollController? scrollController;

  const MoveHistoryWidget({
    super.key,
    required this.moves,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ChessConstants.secondaryBackground,
        borderRadius: ChessConstants.cardRadius,
        boxShadow: ChessConstants.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.list_bullet,
                size: 18,
                color: Colors.grey[700],
              ),
              const SizedBox(width: 8),
              Text(
                'Move History',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: moves.isEmpty
                ? Center(
                    child: Text(
                      'No moves yet',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 13,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    itemCount: moves.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${index + 1}.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              moves[index],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}