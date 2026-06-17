import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen>
    with SingleTickerProviderStateMixin {
  int _selectedPlan = 1; // default to "yearly" like every real paywall does
  bool _isProcessing = false; // true while the Lottie overlay is showing

  late final AnimationController _lottieController;

  final List<_Plan> _plans = const [
    _Plan(title: 'Weekly', price: '\$4.99', sub: 'per week', badge: null),
    _Plan(
      title: 'Yearly',
      price: '\$39.99',
      sub: 'per year (\$3.33/mo)',
      badge: 'BEST VALUE',
    ),
    _Plan(title: 'Lifetime', price: '\$89.99', sub: 'one-time', badge: null),
  ];

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(vsync: this);
    _lottieController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onLottieFinished();
      }
    });
  }

  @override
  void dispose() {
    _lottieController.dispose();
    super.dispose();
  }

  Future<void> _onContinuePressed() async {
    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);
  }

  // Called once the Lottie's natural playthrough finishes.
  void _onLottieFinished() {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD60A), Color(0xFFFF9F0A)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD60A).withValues(alpha: 0.35),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.flashlight_on_rounded,
                      size: 44,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Unlock Lumen Pro',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get unlimited access to premium illumination,\non-device, ad-free, AI-enhanced brightness.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildFeatureRow(
                    Icons.bolt_rounded,
                    'Unlimited light activations',
                  ),
                  _buildFeatureRow(
                    Icons.auto_awesome,
                    'AI-Powered Brightness Engine™',
                  ),
                  _buildFeatureRow(
                    Icons.shield_outlined,
                    'Premium darkness protection',
                  ),
                  _buildFeatureRow(
                    Icons.cloud_sync_outlined,
                    'Cross-device light sync',
                  ),
                  const SizedBox(height: 28),
                  ...List.generate(_plans.length, (i) {
                    final plan = _plans[i];
                    final selected = _selectedPlan == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildPlanTile(plan, selected, () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedPlan = i);
                      }),
                    );
                  }),
                  const SizedBox(height: 8),
                  Text(
                    'Recurring billing. Cancel anytime in fictional settings.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            // Dimmed backdrop + Lottie overlay, shown only while "processing".
            if (_isProcessing) ...[
              Positioned.fill(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _isProcessing ? 1 : 0,
                  child: Container(color: Colors.black.withValues(alpha: 0.6)),
                ),
              ),
              Center(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _isProcessing ? 1 : 0,
                  child: SizedBox(
                    height: 120,
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Lottie.asset(
                        'assets/face.json',
                        controller: _lottieController,
                        repeat: false,
                        onLoaded: (composition) {
                          _lottieController.duration = composition.duration;
                          _lottieController.forward(from: 0);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: BoxDecoration(
          color: const Color(0xFF0C0C0E),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD60A),
                foregroundColor: Colors.black,
                disabledBackgroundColor: const Color(
                  0xFFFFD60A,
                ).withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              onPressed: _isProcessing ? null : _onContinuePressed,
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD60A).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFFFFD60A)),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanTile(_Plan plan, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? const Color(0xFFFFD60A).withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.03),
          border: Border.all(
            color: selected
                ? const Color(0xFFFFD60A)
                : Colors.white.withValues(alpha: 0.08),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? const Color(0xFFFFD60A) : Colors.white38,
              size: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        plan.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (plan.badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD60A),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            plan.badge!,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plan.sub,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              plan.price,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Plan {
  final String title;
  final String price;
  final String sub;
  final String? badge;

  const _Plan({
    required this.title,
    required this.price,
    required this.sub,
    this.badge,
  });
}
