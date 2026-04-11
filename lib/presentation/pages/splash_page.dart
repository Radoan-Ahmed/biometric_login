import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../widgets/shared_widgets.dart';
import 'login_page.dart';
import 'registration_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade  = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn),
    );
    _scale = Tween<double>(begin: 0.7, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _ctrl.forward();

    // Initialize after animation starts
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) context.read<AuthCubit>().initialize();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        Widget? page;

        if (state is AuthNeedsRegistration) {
          page = const RegistrationPage();
        } else if (state is AuthNeedsLogin) {
          page = LoginPage(
            userId: state.userId,
            displayName: state.displayName,
          );
        } else if (state is AuthRegistered) {
          page = LoginPage(userId: state.userId);
        }

        if (page != null) {
          Navigator.of(context).pushReplacement(PageRouteBuilder(
            pageBuilder: (_, __, ___) => page!,
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 450),
          ));
        }
      },
      child: BkashScaffold(
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BkashLogo(size: 100),
                  const SizedBox(height: 24),
                  const Text('bKash',
                    style: TextStyle(
                      color: Colors.white, fontSize: 36,
                      fontWeight: FontWeight.bold, letterSpacing: 2,
                    )),
                  const SizedBox(height: 8),
                  Text('Simple. Fast. Secure.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 15, letterSpacing: 1,
                    )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
