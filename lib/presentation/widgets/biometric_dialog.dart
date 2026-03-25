import 'package:flutter/material.dart';

class BiometricDialog extends StatelessWidget {
  final VoidCallback onAuthenticate;
  final VoidCallback onCancel;

  const BiometricDialog({
    super.key,
    required this.onAuthenticate,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // bKash logo
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFE2136E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  'b',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Fingerprint Login',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Place your finger on the sensor to sign in to bKash',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // Pulsing fingerprint icon — tapping it also triggers auth
            _PulsingFingerprintIcon(onTap: onAuthenticate),

            const SizedBox(height: 16),
            Text(
              'Touch sensor to authenticate',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),

            // Primary button triggers the native biometric prompt directly
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onAuthenticate,
                icon: const Icon(Icons.fingerprint, size: 20),
                label: const Text(
                  'Use Fingerprint',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2136E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onCancel,
              child: Text(
                'Use PIN instead',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingFingerprintIcon extends StatefulWidget {
  final VoidCallback onTap;
  const _PulsingFingerprintIcon({required this.onTap});

  @override
  State<_PulsingFingerprintIcon> createState() =>
      _PulsingFingerprintIconState();
}

class _PulsingFingerprintIconState extends State<_PulsingFingerprintIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _opacityAnim = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: Opacity(
              opacity: _opacityAnim.value,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE2136E).withOpacity(0.15),
                  border: Border.all(
                    color: const Color(0xFFE2136E).withOpacity(0.45),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.fingerprint,
                  size: 56,
                  color: Color(0xFFE2136E),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
