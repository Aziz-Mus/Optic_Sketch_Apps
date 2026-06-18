import 'package:cloud_firestore/cloud_firestore.dart';

class DrawingModel {
  // Deklarasi Variabel
  final String id;
  final String name;
  final String imageUrl;
  final double x;
  final double y;
  final double scale;
  final double opacity;
  final bool isGrayScale;
  final DateTime savedAt;

  DrawingModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.x,
    required this.y,
    required this.scale,
    required this.opacity,
    required this.isGrayScale,
    required this.savedAt
  });

  factory DrawingModel.fromFirestore(DocumentSnapshot doc) {
    // Ubah data menjadi map
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return DrawingModel(
      id:  doc.id,
      name: data['name'] ?? 'Untitled',
      imageUrl: data['imageUrl'] ?? '',
      // to double untuk mengatasi jika data berubah menjadi int
      x: (data['x'] ?? 0).toDouble(),
      y: (data['y'] ?? 0).toDouble(),
      scale: (data['scale'] ?? 1.0).toDouble(),
      opacity: (data['opacity'] ?? 0.5).toDouble(),
      isGrayScale: data['isGrayScale'] ?? false,
      // Konversi timestamp dari firestore ke DateTime
      savedAt: (data['savedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Method toMap untuk mempermudah saat save data ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'name':name,
      'imageUrl': imageUrl,
      'x': x,
      'y': y,
      'scale': scale,
      'opacity': opacity,
      'isGrayScale': isGrayScale,
      'savedAt': Timestamp.fromDate(savedAt)
    };
  }
}