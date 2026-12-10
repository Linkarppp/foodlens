import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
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
            ? CachedNetworkImage(
                imageUrl: url,
                width: width ?? double.infinity,
                height: height,
                fit: BoxFit.cover,
                memCacheWidth: memCacheWidth,
                fadeInDuration: const Duration(milliseconds: 220),
                placeholder: (_, __) => _buildPlaceholder(),
                errorWidget: (_, __, ___) => _buildFallback(),
              )
            : _buildFallback(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surfaceTonal,
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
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
