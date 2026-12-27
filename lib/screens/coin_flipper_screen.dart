// lib/screens/coin_flipper_screen.dart

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logics/coin_flipper_logic.dart';
import '../models/coin_flip_state.dart';
import '../widgets/base_feature_screen.dart';
import '../widgets/coin_3d_widget.dart';

class CoinFlipperScreen extends StatefulWidget {
  const CoinFlipperScreen({super.key});

  @override
  State<CoinFlipperScreen> createState() => _CoinFlipperScreenState();
}

class _CoinFlipperScreenState extends State<CoinFlipperScreen>
    with SingleTickerProviderStateMixin {
  static const Color _brandOrange = Color(0xFFF4750A);
  static const Duration _flipDuration = Duration(milliseconds: 1400);

  late final AnimationController _controller;
  late Animation<double> _rotationAnimation;

  CoinFlipState _state = const CoinFlipState();
  CoinSide? _pendingResult;
  bool _isFlipping = false;
  double _startAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _flipDuration);
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.addStatusListener(_onAnimationStatusChanged);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onAnimationStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && _pendingResult != null) {
      final result = _pendingResult!;
      setState(() {
        _state = _state.recordFlip(result);
        _startAngle = result == CoinSide.heads ? 0.0 : pi;
        _pendingResult = null;
        _isFlipping = false;
      });
    }
  }

  void _flipCoin() {
    if (_isFlipping) return;

    final nextSide = CoinFlipperLogic.flipSide();
    final deltaAngle = CoinFlipperLogic.targetRotationRadians(
      fromSide: _state.currentSide,
      toSide: nextSide,
    );

    setState(() {
      _pendingResult = nextSide;
      _isFlipping = true;
      _rotationAnimation = Tween<double>(
        begin: _startAngle,
        end: _startAngle + deltaAngle,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
    });

    _controller.forward(from: 0.0);
  }

  void _resetStats() {
    if (_isFlipping) return;
    setState(() {
      _state = _state.reset();
      _startAngle = 0.0;
      _rotationAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BaseFeatureScreen(
        showHeader: true,
        headerTitle: 'Random Kit+ Idle',
        headerSubtitle: 'Coin Flipper',
        onBackPressed: () => Navigator.of(context).pop(),
        adUnitIdKey: 'ADMOB_BANNER_ID_COIN',
        children: [
          // 3-card scoreboard header (matching Tic Tac Toe)
          _buildScoreboard(),
          const SizedBox(height: 16),

          // Status banner
          _buildStatusBanner(),
          const SizedBox(height: 12),

          // 3D animated coin
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final angle = _isFlipping
                  ? _rotationAnimation.value
                  : _startAngle;
              return Coin3DWidget(
                angleRadians: angle,
                flipProgress: _controller.value,
                isFlipping: _isFlipping,
                size: 176,
                onTap: _flipCoin,
              );
            },
          ),
          const SizedBox(height: 8),

          // Hint text
          Text(
            _isFlipping ? 'Tossing coin...' : 'Tap the coin or button to flip',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),

          // Action buttons
          _buildActionButtons(),
          const SizedBox(height: 16),

          // Recent flip history
          _buildHistoryStrip(),
        ],
      ),
    );
  }

  Widget _buildScoreboard() {
    final headsPct = CoinFlipperLogic.headsPercentage(
      _state.headsCount,
      _state.tailsCount,
    );

    return Row(
      children: [
        Expanded(
          child: _buildScoreCard(
            label: 'HEADS',
            score: '${_state.headsCount}',
            subtitle: _state.totalFlips > 0
                ? '${headsPct.toStringAsFixed(0)}%'
                : '--',
            color: Colors.amber.shade800,
            bgGradient: [
              Colors.amber.shade50,
              Colors.amber.shade100.withAlpha(140),
            ],
            borderColor: Colors.amber.shade300,
            icon: Icons.workspace_premium_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildScoreCard(
            label: 'TOTAL',
            score: '${_state.totalFlips}',
            subtitle: _state.streakCount >= 2 && _state.streakSide != null
                ? '${_state.streakCount}x ${_state.streakSide!.shortLabel}'
                : 'FLIPS',
            color: Colors.grey.shade700,
            bgGradient: [
              Colors.grey.shade100,
              Colors.grey.shade200.withAlpha(120),
            ],
            borderColor: Colors.grey.shade300,
            icon: Icons.autorenew_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildScoreCard(
            label: 'TAILS',
            score: '${_state.tailsCount}',
            subtitle: _state.totalFlips > 0
                ? '${(100 - headsPct).toStringAsFixed(0)}%'
                : '--',
            color: _brandOrange,
            bgGradient: [
              Colors.orange.shade50,
              Colors.orange.shade100.withAlpha(120),
            ],
            borderColor: Colors.orange.shade300,
            icon: Icons.stars_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreCard({
    required String label,
    required String score,
    required String subtitle,
    required Color color,
    required List<Color> bgGradient,
    required Color borderColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgGradient,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            score,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    final String text;
    final Color color;
    final Color bgColor;

    if (_isFlipping) {
      text = 'FLIPPING...';
      color = _brandOrange;
      bgColor = Colors.orange.shade50;
    } else if (_state.totalFlips == 0) {
      text = 'READY TO FLIP';
      color = _brandOrange;
      bgColor = Colors.orange.shade50;
    } else {
      final isHeads = _state.currentSide == CoinSide.heads;
      text = isHeads ? 'RESULT: HEADS' : 'RESULT: TAILS';
      color = isHeads ? Colors.amber.shade800 : _brandOrange;
      bgColor = isHeads ? Colors.amber.shade50 : Colors.orange.shade50;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: color,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: _isFlipping ? null : _flipCoin,
          icon: Icon(
            _isFlipping ? Icons.hourglass_top_rounded : Icons.casino_rounded,
            color: Colors.white,
            size: 22,
          ),
          label: Text(
            _isFlipping ? 'FLIPPING...' : 'FLIP COIN',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _brandOrange,
            disabledBackgroundColor: Colors.orange.shade300,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            shadowColor: _brandOrange.withValues(alpha: 0.45),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orange.shade200, width: 1.5),
          ),
          child: IconButton(
            onPressed: _isFlipping || _state.totalFlips == 0
                ? null
                : _resetStats,
            tooltip: 'Reset Stats',
            icon: Icon(
              Icons.restart_alt_rounded,
              color: _isFlipping || _state.totalFlips == 0
                  ? Colors.grey.shade400
                  : _brandOrange,
              size: 26,
            ),
            padding: const EdgeInsets.all(13),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryStrip() {
    if (_state.history.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade100, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RECENT FLIPS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _state.history.map((side) {
              final isHeads = side == CoinSide.heads;
              return Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isHeads
                        ? [Colors.amber.shade300, Colors.amber.shade600]
                        : [Colors.orange.shade400, _brandOrange],
                  ),
                ),
                child: Text(
                  side.shortLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
