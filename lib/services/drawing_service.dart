import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../app_constant.dart';
import '../models/drawing_model.dart';

class DrawingService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Ambil UID user yang sedang login
  String get _uid => _auth.currentUser!.uid;

  // Referensi sub-koleksi drawing milik user
  CollectionReference get _drawingRef =>
      _db.collection('users').doc(_uid).collection('saved_drawings');

  // Upload foto ke cloudinary, kembalikan URL
  Future<String?> uploadToCloudinary(File imageFile) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1'
      '/${AppConstant.cloudinaryName}/image/upload',
    );

    final req = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConstant.cloudinaryUploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final res = await req.send();
    if (res.statusCode == 200) {
      final body = jsonDecode(await res.stream.bytesToString());
      return body['secure_url'] as String;
    }
    return null;
  }

  // CEK apakah sudah sampai batas maksimal
  Future<bool> hasReachedLimit() async {
    final snap = await _drawingRef.get();
    return snap.docs.length >= AppConstant.maxDrawing;
  }

  // SAVE drawing ke firestore
  Future<void> saveDrawing({
    required String imageUrl,
    required double x,
    required double y,
    required double scale,
    required double opacity,
    required bool isGrayscale,
    required String name,
  }) async {
    await _drawingRef.add({
      'imageUrl': imageUrl,
      'x': x,
      'y': y,
      'scale': scale,
      'opacity': opacity,
      'isGrayscale': isGrayscale,
      'name': name,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  // GET stream real-time drawings user
  Stream<QuerySnapshot> getDrawingsStream() {
    return _drawingRef.orderBy('savedAt', descending: true).snapshots();
  }

  // UPDATE drawing yang sudah ada
  Future<void> updateDrawing({
    required String docId,
    required double x,
    required double y,
    required double scale,
    required double opacity,
    required bool isGrayscale,
    required String name,
  }) async {
    await _drawingRef.doc(docId).update({
      'x'          : x,
      'y'          : y,
      'scale'      : scale,
      'opacity'    : opacity,
      'isGrayscale': isGrayscale,
      'name'       : name,
      'savedAt'    : FieldValue.serverTimestamp(),
    });
  }

  // DELETE drawing
  Future<void> deleteDrawing(String docId) => _drawingRef.doc(docId).delete();
}
