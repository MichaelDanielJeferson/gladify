import 'package:flutter/material.dart';

class WidgetProfile extends StatefulWidget {
  final String imageUrl;
  final double size;

  const WidgetProfile({
    Key? key,
    required this.imageUrl,
    this.size = 80.0,
  }) : super(key: key);

  @override
  _WidgetProfileState createState() => _WidgetProfileState();
}

class _WidgetProfileState extends State<WidgetProfile> {
  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.network(
        widget.imageUrl,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade300,
            ),
            child: Icon(
              Icons.person,
              size: widget.size * 0.6,
              color: Colors.white,
            ),
          );
        },
      ),
    );
  }
}

//cara memanggil = WidgetProfile(imageUrl: "https://example.com/user-profile.jpg", size: 50)