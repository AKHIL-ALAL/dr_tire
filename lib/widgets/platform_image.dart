import 'package:flutter/material.dart';
import 'platform_image_stub.dart'
    if (dart.library.html) 'platform_image_web.dart';

class PlatformImage extends StatelessWidget {
  final String imageUrl;
  const PlatformImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return buildPlatformImage(imageUrl);
  }
}
