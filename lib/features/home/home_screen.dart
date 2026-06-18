import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../services/auth_service.dart';
import '../../services/drawing_service.dart';
import '../../models/drawing_model.dart';
import '../../app_constant.dart';

import 'widgets/new_drawing_banner.dart';
import 'widgets/drawing_card.dart';
import '../sketch/sketch_screen.dart';
import '../sketch/sketch_provider.dart';
import '../../core/widgets/premium_dialog.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  // Pilih foto dari galeri atau kamera
  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => SketchProvider(),
            child: SketchScreen(imageFile: File(picked.path)),
          ),
        ),
      );
    }
  }

  void _showPickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Reference Photo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Photo Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(context, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(context, ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Greeting dinamis berdasarkan jam
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 15) return 'Good Afternoon';
    if (hour < 18) return 'Good Evening';
    return 'Good Night';
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final drawingService = DrawingService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => _showProfileSheet(context, authService),
                      child: const CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Container(
                      child: FutureBuilder<String?>(
                        future: authService.getUsername(),
                        builder: (ctx, snap) {
                          final name = snap.data ?? 'Artist';
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '${_greeting()}, $name!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const Text(
                                'What do you want to draw today?',
                                style: TextStyle(
                                  color: AppColors.textMedium,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(
                        Icons.brush_outlined,
                        color: AppColors.primary,
                      ),
                    )
                  ],
                ),
              ),
            ),

            // Banner Buat Gamabr baru
            SliverToBoxAdapter(
              child: StreamBuilder<QuerySnapshot>(
                stream: drawingService.getDrawingsStream(),
                builder: (stx, snap) {
                  return NewDrawingBanner(
                    onTap: () => _showPickerSheet(context),
                  );
                },
              ),
            ),

            // Header "Simpanan"
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsGeometry.fromLTRB(20, 8, 8, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Last Save',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    StreamBuilder<QuerySnapshot>(
                      stream: drawingService.getDrawingsStream(),
                      builder: (context, snapshot) {
                        int count = 0;
                        if (snapshot.hasData) {
                          count = snapshot.data!.docs.length;
                        }
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Text(
                            '$count/${AppConstant.maxDrawing} Image',
                            style: const TextStyle(
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Grid Drawing
            StreamBuilder<QuerySnapshot>(
              stream: drawingService.getDrawingsStream(),
              builder: (ctx, snap) {
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return SliverToBoxAdapter(child: _buildEmptyState());
                }
                final docs = snap.data!.docs;
                return SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((ctx, i) {
                      final drawing = DrawingModel.fromFirestore(docs[i]);
                      return DrawingCard(
                        drawing: drawing,
                        onDelete: () =>
                            _confirmDelete(context, drawingService, drawing.id),
                        onTap: () async {
                          // Download image dari URL lalu buka SketchScreen
                          try {
                            final http.Response response = await http.get(
                              Uri.parse(drawing.imageUrl),
                            );
                            final tempDir = await getTemporaryDirectory();
                            final file = File(
                              '${tempDir.path}/${drawing.id}.jpg',
                            );
                            await file.writeAsBytes(response.bodyBytes);
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChangeNotifierProvider(
                                    create: (_) => SketchProvider(),
                                    child: SketchScreen(
                                      imageFile: file,
                                      savedDrawing:
                                          drawing, // <-- restore posisi
                                    ),
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to open image: $e'),
                                ),
                              );
                            }
                          }
                        },
                      );
                    }, childCount: docs.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 64,
            color: AppColors.textLight,
          ),
          SizedBox(height: 12),
          Text(
            'No savings yet',
            style: TextStyle(
              color: AppColors.textMedium,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Tap the blue banner above to start',
            style: TextStyle(color: AppColors.textLight, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context, AuthService auth) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.red),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await auth.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Delete Drawing Dialog
  void _confirmDelete(
    BuildContext context,
    DrawingService svc,
    String id,
  ) {
    showDialog(
      context: context,
      builder: (_) => PremiumDialog(
        title: 'Delete Sketch?',
        description: 'This sketch will be permanently deleted and cannot be restored.',
        icon: Icons.delete_outline_rounded,
        iconColor: Colors.red,
        confirmText: 'Delete',
        confirmColor: Colors.red,
        onCancel: () => Navigator.pop(context),
        onConfirm: () {
          svc.deleteDrawing(id);
          Navigator.pop(context);
        },
      ),
    );
  }
}
