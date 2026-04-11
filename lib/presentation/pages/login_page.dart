import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../widgets/shared_widgets.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  final String userId;
  final String? displayName;

  const LoginPage({
    super.key,
    required this.userId,
    this.displayName,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isAuthenticating = false;

  void _authenticate() {
    context.read<AuthCubit>().loginWithBiometric(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading || state is AuthVerifying) {
          setState(() => _isAuthenticating = true);
        } else {
          setState(() => _isAuthenticating = false);
        }

        if (state is AuthAuthenticated) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => HomePage(
                accessToken: state.accessToken,
                displayName: state.displayName,
              ),
              transitionsBuilder: (_, anim, __, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        }

        if (state is AuthError) {
          setState(() => _isAuthenticating = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Row(children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(state.message)),
            ]),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _authenticate,
            ),
          ));
        }
      },
      child: BkashScaffold(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BkashLogo(size: 88),
              const SizedBox(height: 24),
              const Text(
                'bKash',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.displayName != null
                    ? 'Welcome back, ${widget.displayName}'
                    : 'Welcome back',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 64),

              // Animated fingerprint button
              _BiometricButton(
                isLoading: _isAuthenticating,
                onTap: _isAuthenticating ? null : _authenticate,
              ),

              const SizedBox(height: 20),
              Text(
                _isAuthenticating
                    ? 'Verifying with server...'
                    : 'Touch to sign in with fingerprint',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),

              const Spacer(),

              // Reset / re-register option
              TextButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Re-register fingerprint?'),
                      content: const Text(
                        'This will delete your current biometric key and '
                        'ask you to register again.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Re-register'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    context.read<AuthCubit>().logout();
                  }
                },
                child: Text(
                  'Use a different account',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _BiometricButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback? onTap;
  const _BiometricButton({required this.isLoading, this.onTap});

  @override
  State<_BiometricButton> createState() => _BiometricButtonState();
}

class _BiometricButtonState extends State<_BiometricButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _scale   = Tween(begin: 0.93, end: 1.07).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    _opacity = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.scale(
          scale: widget.isLoading ? 1.0 : _scale.value,
          child: Opacity(
            opacity: widget.isLoading ? 1.0 : _opacity.value,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(
                  widget.isLoading ? 0.28 : 0.18,
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 2.5,
                ),
              ),
              child: widget.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Icon(
                      Icons.fingerprint,
                      size: 68,
                      color: Colors.white,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
