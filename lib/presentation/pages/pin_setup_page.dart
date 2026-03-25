import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../widgets/num_pad.dart';
import '../widgets/pin_dot_indicator.dart';

class PinSetupPage extends StatefulWidget {
  const PinSetupPage({super.key});

  @override
  State<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends State<PinSetupPage> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  String? _errorMessage;
  static const int _pinLength = 5;

  void _onKeyPressed(String key) {
    setState(() {
      _errorMessage = null;
      if (!_isConfirming) {
        if (_pin.length < _pinLength) {
          _pin += key;
          if (_pin.length == _pinLength) {
            Future.delayed(const Duration(milliseconds: 200), () {
              if (mounted) {
                setState(() => _isConfirming = true);
              }
            });
          }
        }
      } else {
        if (_confirmPin.length < _pinLength) {
          _confirmPin += key;
          if (_confirmPin.length == _pinLength) {
            Future.delayed(const Duration(milliseconds: 200), () {
              if (mounted) _verifyAndSave();
            });
          }
        }
      }
    });
  }

  void _onDelete() {
    setState(() {
      _errorMessage = null;
      if (!_isConfirming) {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        }
      }
    });
  }

  void _verifyAndSave() {
    if (_pin == _confirmPin) {
      context.read<AuthCubit>().setupNewPin(_pin);
    } else {
      setState(() {
        _errorMessage = 'PINs do not match. Please try again.';
        _confirmPin = '';
        _isConfirming = false;
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPin = _isConfirming ? _confirmPin : _pin;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is PinSetupSuccess) {
          context.read<AuthCubit>().initialize();
        } else if (state is AuthError) {
          setState(() => _errorMessage = state.message);
        }
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE2136E), Color(0xFF9C0D50)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 50),

                // Logo
                _buildLogo(),
                const SizedBox(height: 40),

                // Title
                Text(
                  _isConfirming ? 'Confirm your PIN' : 'Create a PIN',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isConfirming
                      ? 'Enter your PIN again to confirm'
                      : 'Set a 5-digit PIN to secure your account',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // PIN Dots
                PinDotIndicator(
                  pinLength: _pinLength,
                  currentLength: currentPin.length,
                  maxLength: _pinLength,
                ),
                const SizedBox(height: 16),

                // Error
                if (_errorMessage != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),

                const Spacer(),

                // Numpad
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: NumPad(
                    onKeyPressed: _onKeyPressed,
                    onDelete: _onDelete,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'b',
          style: TextStyle(
            color: Color(0xFFE2136E),
            fontSize: 38,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}
