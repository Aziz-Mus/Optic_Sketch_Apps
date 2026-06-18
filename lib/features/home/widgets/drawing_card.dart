import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/drawing_model.dart';
import '../../../app_constant.dart';

class DrawingCard extends StatelessWidget {
  final DrawingModel drawing;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const DrawingCard({
    super.key,
    required this.drawing,
    this.onTap,
    this.onDelete,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1 : Foto (dengan hero untuk animasi transisi)
            Hero(
              tag: drawing.id,
              child: Image.network(
                drawing.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (ctx, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (ctx, r, st) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),

            // Layer 2 : Gradient Shadow bawah
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                    stops: const [0.5, 1.0]
                  )
                ),
              ),
            ),

            // Layer 3 : Teks nama dan tanggal
            Positioned(
              bottom: 8,
              left: 10,
              right: 36,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    drawing.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    DateFormat('dd MMM yyyy').format(drawing.savedAt),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11
                    ),
                  )
                ],
              ),
            ),

            // Layer 4 : Toombol hapus pojok kanan atas
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color.fromARGB(255, 136, 136, 136),
                  size: 20,
                ),
                tooltip: 'Hapus',
              ),
            )
          ],
        ),
      ),
    );
  }
}
