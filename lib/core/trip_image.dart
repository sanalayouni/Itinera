import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:itinera/core/app_colors.dart';

class TripImage extends StatelessWidget {
  const TripImage({super.key, required this.url, required this.height});

  final String? url;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      height: height,
      width: double.infinity,
      color: AppColors.primary,
      child: const Icon(Icons.flight_takeoff, size: 40, color: Colors.white54),
    );

    final imageUrl = url;
    if (imageUrl == null) return fallback;

    return CachedNetworkImage(
      imageUrl: imageUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}