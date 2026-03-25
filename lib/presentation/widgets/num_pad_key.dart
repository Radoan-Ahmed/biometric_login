import 'package:flutter/material.dart';

class NumPadKey extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Widget? child;
  final bool isSpecial;

  const NumPadKey({
    super.key,
    this.label = '',
    this.onTap,
    this.child,
    this.isSpecial = false,
  });

  @override
  State<NumPadKey> createState() => _NumPadKeyState();
}

class _NumPadKeyState extends State<NumPadKey>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _controller.forward();
  void _onTapUp(_) {
    _controller.reverse();
    widget.onTap?.call();
  }

  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.isSpecial
                ? Colors.transparent
                : Colors.white.withOpacity(0.15),
            border: widget.isSpecial
                ? null
                : Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
          ),
          child: Center(
            child: widget.child ??
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
