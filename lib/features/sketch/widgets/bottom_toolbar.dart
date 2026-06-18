import 'package:flutter/material.dart';
import 'package:optic_sketch_app/app_constant.dart';
import 'package:provider/provider.dart';
import '../sketch_provider.dart';
import '../../../core/widgets/premium_dialog.dart';

class BottomToolbar extends StatelessWidget {
  const BottomToolbar({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 16,
        top: 20,
        left: 16,
        right: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
        ),
      ),
      child: Consumer<SketchProvider>(
        builder: (context, provider, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Opacity Slider
              Row(
                children: [
                  const Icon(
                    Icons.brightness_low_rounded,
                    color: Colors.white54,
                    size: 20,
                  ),
                  Expanded(
                    child: Slider(
                      value: provider.opacity,
                      min: 0.05,
                      max: 1.0,
                      activeColor: Colors.white,
                      inactiveColor: Colors.white24,
                      onChanged: provider.setOpacity,
                    ),
                  ),
                  const Icon(
                    Icons.brightness_high_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Baris Tombol
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildToolButton(
                    icon: Icons.undo_rounded,
                    label: 'Undo',
                    color: provider.canUndo ? Colors.white : Colors.white30,
                    tooltip: 'Undo',
                    onPressed: provider.canUndo ? provider.undo : null,
                  ),
                  _buildToolButton(
                    icon: Icons.redo_rounded,
                    label: 'Redo',
                    color: provider.canRedo ? Colors.white : Colors.white30,
                    tooltip: 'Redo',
                    onPressed: provider.canRedo ? provider.redo : null,
                  ),
                  _buildToolButton(
                    icon: Icons.restart_alt_rounded,
                    label: 'Reset',
                    color: Colors.white,
                    tooltip: 'Return to starting position',
                    onPressed: () => _confirmReset(context, provider),
                  ),
                  _buildToolButton(
                    icon: provider.isLocked
                        ? Icons.lock_rounded
                        : Icons.lock_open_rounded,
                    label: provider.isLocked ? 'Lock' : 'Unlock',
                    color: provider.isLocked ? Colors.amber : Colors.white,
                    bgColor: provider.isLocked
                        ? Colors.white24
                        : Colors.white12,
                    tooltip: provider.isLocked ? 'Buka Kunci' : 'Kunci Posisi',
                    onPressed: provider.toggleLock,
                  ),
                  _buildToolButton(
                    icon: Icons.filter_b_and_w_rounded,
                    label: 'B&W',
                    color: provider.isGrayscale ? Colors.white : Colors.black54,
                    bgColor: provider.isGrayscale
                        ? Colors.white24
                        : Colors.white12,
                    tooltip: 'Grayscale',
                    onPressed: provider.toggleGrayScale,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required Color color,
    Color? bgColor,
    required String tooltip,
    VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bgColor ?? Colors.white12,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context, SketchProvider provider) {
    showDialog(
      context: context,
      builder: (_) => PremiumDialog(
        title: 'Reset Position',
        description: 'Return to the starting position of the photo?',
        icon: Icons.restart_alt,
        iconColor: AppColors.primary,
        confirmText: 'Reset',
        onCancel: () => Navigator.pop(context),
        onConfirm: () {
          provider.resetToDefault();
          Navigator.pop(context);
        },
      ),
      // builder: (_) => AlertDialog(
      //   title: const Text('Reset Position?'),
      //   content: const Text('Return to the starting position of the photo?'),
      //   actions: [
      //     TextButton(
      //       onPressed: () => Navigator.pop(context),
      //       child: const Text('Cancel'),
      //     ),
      //     ElevatedButton(
      //       onPressed: () {
      //         provider.resetToDefault();
      //         Navigator.pop(context);
      //       },
      //       child: const Text('Reset'),
      //     ),
      //   ],
      // ),
    );
  }
}
