import 'package:flutter/material.dart';

Widget buildPlatformImage(String url) {
  return Image.network(
    url,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stackTrace) {
      return const Center(child: Text("Image Load Failed", style: TextStyle(color: Colors.red)));
    },
  );
}
