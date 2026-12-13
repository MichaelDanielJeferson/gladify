import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'btn_inkwell.dart';

class BtnFollow extends StatefulWidget {
  final VoidCallback? onPressed;
  final VoidCallback? onAdsPress;
  final bool type;

  const BtnFollow({
    Key? key,
    this.onPressed,
    this.onAdsPress,
    this.type = false,
  }) : super(key: key);

  @override
  State<BtnFollow> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<BtnFollow> {
  bool isFollowed = false;

  void _handleTap() {
    setState(() {
      isFollowed = !isFollowed;
    });
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return BtnInkwell(
      onTap: widget.type
          ? (widget.onAdsPress ?? () {})
          : _handleTap,
      child: widget.type
          ? Stack(
              alignment: Alignment.topCenter,
              children: [
                CustomPaint(
                  painter: BubblePainter(isFollowed),
                  child: const SizedBox(
                    width: 37,
                    height: 40,
                  ),
                ),
                const Positioned(
                  top: 3,
                  child: Icon(
                    Icons.campaign_outlined,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
              ],
            )
          : Stack(
              alignment: Alignment.topCenter,
              children: [
                CustomPaint(
                  painter: BubblePainter(isFollowed),
                  child: const SizedBox(
                    width: 30,
                    height: 31,
                  ),
                ),
                Positioned(
                  top: 3,
                  child: Icon(
                    isFollowed ? Icons.check : FontAwesomeIcons.userPlus.data,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
    );
  }
}

class BubblePainter extends CustomPainter {
  final bool isTransparent;
  BubblePainter(this.isTransparent);
  @override
  void paint(Canvas canvas, Size size) {
    final Rect mainRect = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height - 6,
    );

    final Paint paint = Paint()
      ..color = isTransparent
          ? Colors.transparent
          : Colors.pinkAccent;

    final Path path = Path();

    path.addRRect(
      RRect.fromRectAndRadius(
        mainRect,
        const Radius.circular(4),
      ),
    );

    path.moveTo(size.width / 2 - 4, size.height - 6);
    path.lineTo(size.width / 2 + 4, size.height - 6);
    path.lineTo(size.width / 2, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BubblePainter oldDelegate) {
    return oldDelegate.isTransparent != isTransparent;
  }
}