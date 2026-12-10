import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../core/theme.dart';

class RecipeImage extends StatelessWidget {
  final String? imageUrl;
  final String kategori;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double fallbackIconSize;
  final int? memCacheWidth;

  const RecipeImage({
    super.key,
    required this.imageUrl,
    required this.kategori,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackIconSize = 44,
    this.memCacheWidth = 480,
  });

  static const Map<String, String> _categoryEmojis = {
    'ayam': '🍗',
    'cumi': '🦑',
    'ikan': '🐟',
    'kambing': '🍖',
    'kepiting': '🦀',
    'kerang': '🦪',
    'sapi': '🥩',
    'sayuran': '🥬',
    'tahu': '🧈',
    'tempe': '🥢',
    'telur': '🍳',
    'udang': '🦐',
  };

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(12);
    final url = imageUrl?.trim();
    final hasUrl = url != null &&
        url.isNotEmpty &&
        (url.startsWith('http://') || url.startsWith('https://'));

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        color: AppColors.background,
        child: hasUrl
            ? Stack(
                fit: StackFit.expand,
                children: [
                  _buildFallback(),
                  HtmlElementView.fromTagName(
                    tagName: 'img',
                    onElementCreated: (Object element) {
                      final img = element as web.HTMLImageElement;
                      img.src = url;
                      img.style.width = '100%';
                      img.style.height = '100%';
                      img.style.objectFit = 'cover';
                      img.style.display = 'block';
                      img.style.pointerEvents = 'none';
                      img.loading = 'lazy';
                      img.onerror = ((web.Event _) {
                        img.style.display = 'none';
                      }).toJS;
                    },
                  ),
                ],
              )
            : _buildFallback(),
      ),
    );
  }

  Widget _buildFallback() {
    final emoji = _categoryEmojis[kategori.toLowerCase()] ?? '🥘';
    return Container(
      color: AppColors.background,
      child: Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: fallbackIconSize),
        ),
      ),
    );
  }
}
