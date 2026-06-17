import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'paywall_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _isUnlocked = false; // becomes true after "purchase" + face scan
  bool _isTorchOn = false;

  late final AnimationController _pulseController;
  final ConfettiController _confettiController = ConfettiController();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onFlashlightButtonPressed() async {
    HapticFeedback.mediumImpact();

    if (!_isUnlocked) {
      // First tap ever (or after any reset) -> show the dummy paywall.
      final unlocked = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const PaywallScreen(),
          fullscreenDialog: true,
        ),
      );

      if (unlocked == true) {
        _confettiController.play();
        setState(() {
          _isUnlocked = true;
          _isTorchOn = true;
        });
        
      }
      return;
    }

    // Already "subscribed" -> just toggle the "torch" like a normal app.
    setState(() => _isTorchOn = !_isTorchOn);
  }

  @override
  Widget build(BuildContext context) {
    // Same exact layout in both states — only colors/glow change.
    final bgColor = _isTorchOn ? Colors.white : Colors.black;
    final glowColor = _isTorchOn ? const Color(0xFFFFD60A) : Colors.white24;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: _onFlashlightButtonPressed,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final pulse = _isUnlocked
                              ? 0.0
                              : (_pulseController.value * 14);
                          return AnimatedContainer(
                            duration: Duration(milliseconds: 100),
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: _isTorchOn
                                  ? const RadialGradient(
                                      colors: [
                                        Color(0xFFFFE066),
                                        Color(0xFFFFC400),
                                      ],
                                    )
                                  : const RadialGradient(
                                      colors: [
                                        Color(0xFF2C2C2E),
                                        Color(0xFF1C1C1E),
                                      ],
                                    ),
                              boxShadow: [
                                BoxShadow(
                                  color: glowColor.withValues(alpha: 
                                    _isTorchOn ? 0.55 : 0.18,
                                  ),
                                  blurRadius: 30 + pulse,
                                  spreadRadius: 4 + (pulse / 3),
                                ),
                              ],
                              border: Border.all(
                                color: _isTorchOn
                                    ? Colors.black.withValues(alpha: 0.06)
                                    : Colors.white.withValues(alpha: 0.08),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.flashlight_on_rounded,
                              size: 72,
                              color: _isTorchOn
                                  ? const Color(0xFF1C1C1E)
                                  : Colors.white70,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Column(
                    children: [
                      Text(
                        _isTorchOn
                            ? 'LUMEN PRO IS ACTIVE'
                            : (_isUnlocked
                                  ? 'TAP TO ILLUMINATE'
                                  : 'TAP TO BEGIN'),
                        style: TextStyle(
                          color: _isTorchOn
                              ? Colors.black.withValues(alpha: 0.55)
                              : Colors.white.withValues(alpha: 0.6),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                      if (_isUnlocked) ...[
                        const SizedBox(height: 6),
                        Text(
                          '✦ Pro Member',
                          style: TextStyle(
                            color: const Color(
                              0xFFB8860B,
                            ).withValues(alpha: _isTorchOn ? 0.9 : 0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            numberOfParticles: 30,
            shouldLoop: false,
            blastDirectionality: BlastDirectionality.explosive,
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final isLight = _isTorchOn;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: Duration(milliseconds: 100),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD60A), Color(0xFFFF9F0A)],
                  ),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  size: 18,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Lumen',
                style: TextStyle(
                  color: isLight ? Colors.black87 : Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (_isUnlocked)
            AnimatedContainer(
              duration: Duration(milliseconds: 100),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(
                  0xFFFFD60A,
                ).withValues(alpha: isLight ? 0.16 : 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'PRO',
                style: TextStyle(
                  color: isLight
                      ? const Color(0xFFB8860B)
                      : const Color(0xFFFFD60A),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
