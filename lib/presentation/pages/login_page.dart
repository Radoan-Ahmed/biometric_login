import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../widgets/biometric_dialog.dart';
import '../widgets/num_pad.dart';
import '../widgets/pin_dot_indicator.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  final bool biometricAvailable;
  final bool biometricEnabled;

  const LoginPage({
    super.key,
    required this.biometricAvailable,
    required this.biometricEnabled,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  static const int _pinLength = 5;
  bool _isShaking = false;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyPressed(String key) {
    if (_pin.length < _pinLength) {
      setState(() => _pin += key);
      if (_pin.length == _pinLength) {
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) {
            context.read<AuthCubit>().authenticateWithPin(_pin);
          }
        });
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  void _shakeAndReset() {
    setState(() => _isShaking = true);
    _shakeController.forward().then((_) {
      _shakeController.reset();
      if (mounted) {
        setState(() {
          _pin = '';
          _isShaking = false;
        });
      }
    });
  }

  void _showBiometricDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (dialogContext) => BiometricDialog(
        onAuthenticate: () {
          Navigator.of(dialogContext).pop();
          context.read<AuthCubit>().authenticateWithBiometric();
        },
        onCancel: () => Navigator.of(dialogContext).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Always show the fingerprint button — if device has no biometric,
    // the system will show a helpful error when tapped.
    const showBiometric = true;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) =>
                  HomePage(authMethod: state.method),
              transitionsBuilder: (_, animation, __, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        } else if (state is AuthError) {
          _shakeAndReset();
          _showErrorSnackBar(state.message);
        } else if (state is AuthLoading) {
          // Loading handled inline
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE2136E), Color(0xFF8B0050)],
              stops: [0.0, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 48),

                // bKash Logo
                _buildLogo(),
                const SizedBox(height: 20),

                const Text(
                  'bKash',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter your PIN to continue',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 48),

                // PIN dots with shake
                _buildShakingDots(),

                const SizedBox(height: 12),

                // Loading indicator
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return SizedBox(
                        height: 3,
                        width: 120,
                        child: LinearProgressIndicator(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation(Colors.white),
                        ),
                      );
                    }
                    return const SizedBox(height: 3);
                  },
                ),

                const Spacer(),

                // Fingerprint button (only if biometric enabled)
                if (showBiometric) ...[
                  _buildBiometricButton(),
                  const SizedBox(height: 20),
                ],

                // Number pad
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: NumPad(
                    onKeyPressed: _onKeyPressed,
                    onDelete: _onDelete,
                    showBiometric: showBiometric,
                    onBiometric: _showBiometricDialog,
                  ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'b',
          style: TextStyle(
            color: Color(0xFFE2136E),
            fontSize: 44,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildShakingDots() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final dx = _isShaking
            ? ((_shakeAnimation.value * 8) % 2 == 0 ? 1 : -1) *
                _shakeAnimation.value *
                10
            : 0.0;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: child,
        );
      },
      child: PinDotIndicator(
        pinLength: _pinLength,
        currentLength: _pin.length,
        maxLength: _pinLength,
      ),
    );
  }

  Widget _buildBiometricButton() {
    return GestureDetector(
      onTap: _showBiometricDialog,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: const Icon(
              Icons.fingerprint,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Use fingerprint',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
