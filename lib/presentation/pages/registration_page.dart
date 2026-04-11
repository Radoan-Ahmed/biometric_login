import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../widgets/shared_widgets.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _phoneCtrl = TextEditingController();
  final _nameCtrl  = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _register() {
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 10) {
      _showError('Enter a valid phone number');
      return;
    }
    context.read<AuthCubit>().startRegistration(
      phone: phone,
      name: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthRegistering || state is AuthLoading) {
          setState(() => _loading = true);
        } else {
          setState(() => _loading = false);
        }
        if (state is AuthError) _showError(state.message);
      },
      child: BkashScaffold(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 52),
              const BkashLogo(size: 80),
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
                'Register your fingerprint',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 48),

              // Fingerprint icon
              _FingerprintIcon(isLoading: _loading),
              const SizedBox(height: 12),
              Text(
                _loading
                    ? 'Scanning fingerprint...'
                    : 'Your fingerprint is your key.\nNo password needed.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 36),

              // Name field (optional)
              BkashTextField(
                hint: 'Your name (optional)',
                controller: _nameCtrl,
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 14),

              // Phone field
              BkashTextField(
                hint: '01XXXXXXXXX',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                prefixText: '+880 ',
              ),

              const SizedBox(height: 28),

              BkashButton(
                label: 'Register Fingerprint',
                icon: Icons.fingerprint,
                onTap: _loading ? null : _register,
                isLoading: _loading,
              ),

              const SizedBox(height: 20),
              Text(
                'Your fingerprint private key never leaves this device.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _FingerprintIcon extends StatefulWidget {
  final bool isLoading;
  const _FingerprintIcon({required this.isLoading});

  @override
  State<_FingerprintIcon> createState() => _FingerprintIconState();
}

class _FingerprintIconState extends State<_FingerprintIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulse = Tween(begin: 0.92, end: 1.08)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pulse,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(widget.isLoading ? 0.25 : 0.15),
          border: Border.all(
            color: Colors.white.withOpacity(0.4),
            width: 2,
          ),
        ),
        child: Icon(
          widget.isLoading ? Icons.fingerprint : Icons.fingerprint,
          size: 58,
          color: Colors.white.withOpacity(widget.isLoading ? 1.0 : 0.85),
        ),
      ),
    );
  }
}
