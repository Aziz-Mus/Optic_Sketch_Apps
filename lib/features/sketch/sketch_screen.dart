import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_constant.dart';
import '../../models/drawing_model.dart';
import '../../services/drawing_service.dart';
import 'sketch_provider.dart';
import 'widgets/photo_overlay.dart';
import 'widgets/top_toolbar.dart';
import 'widgets/bottom_toolbar.dart';
import '../../core/widgets/premium_dialog.dart';

class SketchScreen extends StatefulWidget {
  final File imageFile;
  // Opsional: jika dibuka dari saved drawing
  final DrawingModel? savedDrawing;

  const SketchScreen({
    super.key,
    required this.imageFile,
    this.savedDrawing,
  });

  @override
  State<SketchScreen> createState() => _SketchScreenState();
}

class _SketchScreenState extends State<SketchScreen> {
  late CameraController _camCtrl;
  bool _camReady = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _setDefaultPosition();
  }

  Future<void> _initCamera() async {
    final cams = await availableCameras();
    _camCtrl = CameraController(
      cams.first,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _camCtrl.initialize();
    if (mounted) setState(() => _camReady = true);
  }

  void _setDefaultPosition() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SketchProvider>();
      final saved = widget.savedDrawing;

      if (saved != null) {
        // Restore posisi terakhir dari saved drawing
        provider.setDefault(saved.x, saved.y, saved.scale);
        provider.setOpacity(saved.opacity);
        if (saved.isGrayScale != provider.isGrayscale) {
          provider.toggleGrayScale();
        }
      } else {
        // Posisi default untuk gambar baru
        final size = MediaQuery.of(context).size;
        provider.setDefault(
          size.width * 0.1,
          size.height * 0.2,
          0.8,
        );
      }
    });
  }

  // Auto-Hide toolbar
  void _resetHideTimer() {
    _hideTimer?.cancel();
    final provider = context.read<SketchProvider>();
    if (!provider.toolbarVisible) {
      provider.toggleToolbar();
    }
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) context.read<SketchProvider>().toggleToolbar();
    });
  }

  // Save Flow
  Future<void> _onSave() async {
    final provider = context.read<SketchProvider>();
    final service = DrawingService();
    final isUpdate = widget.savedDrawing != null;

    // Cek batas hanya jika ini gambar BARU (bukan update)
    if (!isUpdate && await service.hasReachedLimit()) {
      _showSnack(
        'Maximum ${AppConstant.maxDrawing} images. Delete old images first.',
      );
      return;
    }

    // Tampilkan dialog nama — isi default dengan nama sebelumnya jika update
    final name = await _showNameDialog(
      initialName: widget.savedDrawing?.name ?? '',
    );
    if (name == null || name.isEmpty) return;

    provider.setSaving(true);
    try {
      if (isUpdate) {
        // UPDATE: tidak perlu upload ulang, pakai imageUrl yang ada
        await service.updateDrawing(
          docId: widget.savedDrawing!.id,
          x: provider.photoX,
          y: provider.photoY,
          scale: provider.photoScale,
          opacity: provider.opacity,
          isGrayscale: provider.isGrayscale,
          name: name,
        );
      } else {
        // BARU: upload foto dulu ke Cloudinary
        final url = await service.uploadToCloudinary(widget.imageFile);
        if (url == null) throw Exception('Upload Failed');

        await service.saveDrawing(
          imageUrl: url,
          x: provider.photoX,
          y: provider.photoY,
          scale: provider.photoScale,
          opacity: provider.opacity,
          isGrayscale: provider.isGrayscale,
          name: name,
        );
      }

      if (mounted) {
        _showSnack('Drawing saved!');
        await Future.delayed(const Duration(milliseconds: 800));
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnack('Failed to save: $e');
    } finally {
      if (mounted) provider.setSaving(false);
    }
  }

  // Dialog nama dengan pre-fill nama sebelumnya
  Future<String?> _showNameDialog({String initialName = ''}) async {
    final ctrl = TextEditingController(text: initialName);
    
    // Custom TextField Content for PremiumDialog
    final textFieldContent = TextField(
      controller: ctrl,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'Example: Anatomy Exercise',
        hintStyle: TextStyle(color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );

    return showDialog<String>(
      context: context,
      builder: (_) => PremiumDialog(
        title: 'Save Sketch',
        description: 'Give a name to save your sketch to the cloud gallery.',
        icon: Icons.save_rounded,
        iconColor: AppColors.primary,
        content: textFieldContent,
        confirmText: 'Save',
        onCancel: () => Navigator.pop(context),
        onConfirm: () => Navigator.pop(context, ctrl.text.trim()),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _camCtrl.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_camReady) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => PremiumDialog(
            title: 'Out of Sketch?',
            description: 'Your unsaved drawing progress will be lost forever.',
            icon: Icons.warning_rounded,
            iconColor: Colors.orange,
            cancelText: 'Stay Here',
            confirmText: 'Exit',
            confirmColor: Colors.red,
            onCancel: () => Navigator.pop(context, false),
            onConfirm: () => Navigator.pop(context, true),
          ),
        );
        if (confirm == true && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          onTap: _resetHideTimer,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Layer 1: Camera preview (background)
              // previewSize width/height di-swap karena sensor kamera
              // secara native landscape, tapi HP kita portrait.
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _camCtrl.value.previewSize!.height,
                    height: _camCtrl.value.previewSize!.width,
                    child: CameraPreview(_camCtrl),
                  ),
                ),
              ),

              // Layer 2: Foto referensi interaktif
              PhotoOverlay(imageFile: widget.imageFile),

              // Layer 3: Toolbar atas
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Consumer<SketchProvider>(
                  builder: (ctx, p, _) => AnimatedOpacity(
                    opacity: p.toolbarVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: TopToolbar(onSave: _onSave),
                  ),
                ),
              ),

              // Layer 4: Toolbar bawah
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Consumer<SketchProvider>(
                  builder: (ctx, p, _) => AnimatedOpacity(
                    opacity: p.toolbarVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: const BottomToolbar(),
                  ),
                ),
              ),

              // Layer 5: Loading overlay saat menyimpan
              Consumer<SketchProvider>(
                builder: (ctx, p, _) {
                  if (!p.isSaving) return const SizedBox.shrink();
                  return Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black54,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 16),
                          Text(
                            'Save...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
