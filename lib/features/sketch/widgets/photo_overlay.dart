import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../sketch_provider.dart';

class PhotoOverlay extends StatelessWidget {
  final File imageFile;

  const PhotoOverlay({super.key, required this.imageFile});

  @override
  Widget build(BuildContext context) {
    return Consumer<SketchProvider>(
      builder: (context, provider, _) {
        return Positioned(
          left: provider.photoX,
          top: provider.photoY,
          child: GestureDetector(
            onScaleStart: provider.onGestureStart,
            onScaleUpdate: provider.onGestureUpdate,
            onScaleEnd: provider.onGestureEnd,
            child: Opacity(
              opacity: provider.opacity,
              child: provider.isGrayscale
                ? ColorFiltered(
                    // Rumus luminance standar - salin persis
                    colorFilter: const ColorFilter.matrix([
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0,      0,      0,      1, 0,
                    ]),
                    child: Image.file(
                      imageFile, 
                      width: 300 * provider.photoScale,
                    ),
                  )
                : Image.file(
                    imageFile, 
                    width: 300 * provider.photoScale,
                  ),
            ),
          ),
        );
      },
    );
  }
}
