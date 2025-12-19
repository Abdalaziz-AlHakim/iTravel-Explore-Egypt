import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ImageHelper {
  static Widget buildImage(
    String path, {
    double? height,
    double? width,
    BoxFit fit = BoxFit.cover,
  }) {
    if (path.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: path,
        height: height,
        width: width,
        fit: fit,
        placeholder: (context, url) => Container(
          height: height,
          width: width,
          color: Colors.grey[900],
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => Container(
          height: height,
          width: width,
          color: Colors.grey[900],
          child: const Icon(Icons.error, color: Colors.white),
        ),
      );
    } else {
      return Image.asset(
        path,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            color: Colors.grey[900],
            child: const Center(
              child: Icon(Icons.image_not_supported, color: Colors.white),
            ),
          );
        },
      );
    }
  }

  static ImageProvider getImageProvider(String path) {
    if (path.startsWith('http')) {
      return CachedNetworkImageProvider(path);
    } else {
      return AssetImage(path);
    }
  }
}
