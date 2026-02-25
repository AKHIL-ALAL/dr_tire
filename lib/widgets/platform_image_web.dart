import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

Widget buildPlatformImage(String url) {
  // Use a unique view type for each URL to avoid caching issues or collisions
  final String viewType = 'img-${url.hashCode}';
  
  // Register the view factory
  // ignore: undefined_prefixed_name
  ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
    final img = html.ImageElement();
    img.src = url;
    img.style.width = '100%';
    img.style.height = '100%';
    img.style.objectFit = 'contain';
    img.style.border = 'none';
    return img;
  });

  return HtmlElementView(viewType: viewType);
}
