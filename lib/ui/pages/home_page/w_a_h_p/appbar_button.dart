import 'package:flutter/material.dart';
import '../../../widgets/text/app_text_style.dart';
import '../../../widgets/widget_lain/shadow.dart';

class AppbarButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String text;
  final bool showLiveDot;
  final IconData? icon;

  const AppbarButton({
    Key? key,
    required this.onPressed,
    required this.text,
    this.showLiveDot = false,
    this.icon
  }) : super(key: key);

  @override
  State<AppbarButton> createState() => _AppbarButtonState();
}

class _AppbarButtonState extends State<AppbarButton>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _animation = Tween<double>(begin: 0.8, end: 1.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildLiveDot() {
    return SizedBox(
      width: 12,
      height: 12,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: _animation.value,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.withOpacity(0.4),
                  ),
                ),
              ),
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ],
        );
      },
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: widget.onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showLiveDot) ...[
            _buildLiveDot(),
            const SizedBox(width: 6),
          ],
          if (widget.icon != null) ...[
            Icon(widget.icon, color: Colors.white, size: 15)
          ],
          Text(
            widget.text,
            style: AppTextStyle.text14bold.copyWith(
              shadows: Shadows.textShadow,
            ),
          ),
        ],
      ),
    );
  }
}