import 'package:flutter/material.dart';
import '../../../app_constant.dart';

class NewDrawingBanner extends StatelessWidget {
  final VoidCallback onTap;
  const NewDrawingBanner({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            height: 160,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF3B2E99)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                ),
                boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                    ),
                ],
            ),
            padding: const EdgeInsets.all(24),
            child: Row(
                children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                const Text(
                                    "Create New Image",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                    ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                    "Start your sketch from camera or galery",
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                    ),
                                )
                            ],
                        ),
                    ),
                    const SizedBox(width: 10),
                    const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(
                            Icons.add,
                            color: AppColors.primary,
                            size: 32,
                        ),
                    )
                ],
            ),
        ),
    );
  }
}
