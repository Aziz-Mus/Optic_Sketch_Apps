import 'package:flutter/material.dart';

// Data class untuk menyimpan snapshot posisi foto (undo/redo)
class PhotoState {
  final double x, y, scale;
  const PhotoState({required this.x, required this.y, required this.scale});
}

// SketchProvider - state management seluruh halaman sketsa
class SketchProvider extends ChangeNotifier {
  // Posisi dan Ukuran Foto
  double photoX = 0;
  double photoY = 0;
  double photoScale = 1.0;
  double _defaultX = 0, _defaultY = 0, _defaultScale = 1.0;

  // Kontrol Tampilan
  double opacity = 0.5;
  bool isGrayscale = false;
  bool isLocked = false;

  // Undo/Redo
  final List<PhotoState> _undoStack = [];
  final List<PhotoState> _redoStack = [];

  // Gesture Internal
  double _panOffsetX = 0, _panOffsetY = 0;
  double _scaleStart = 1.0;

  // UI State
  bool isSaving = false;
  bool toolbarVisible = true;

  // Getters
  bool get canUndo => _undoStack.length > 1;
  bool get canRedo => _redoStack.isNotEmpty;

  // Setup posisi default
  void setDefault(double x, double y, double scale) {
    _defaultX = x;
    _defaultY = y;
    _defaultScale = scale;
    photoX = x;
    photoY = y;
    photoScale = scale;
    _pushHistory();
    notifyListeners();
  }

  // Gesture Handler
  void onGestureStart(ScaleStartDetails d) {
    if (isLocked) return;
    _panOffsetX = d.focalPoint.dx - photoX;
    _panOffsetY = d.focalPoint.dy - photoY;
    _scaleStart = photoScale;
  }

  void onGestureUpdate(ScaleUpdateDetails d) {
    if (isLocked) return;
    
    // Hitung skala baru (dibatasi 0.1 sampai 5.0)
    final newScale = (_scaleStart * d.scale).clamp(0.1, 5.0);
    
    // Seberapa besar perubahannya dibanding awal sentuhan
    final effectiveRatio = newScale / _scaleStart;

    // Kunci posisi gambar di bawah jari (pan + zoom jadi satu)
    photoX = d.focalPoint.dx - (_panOffsetX * effectiveRatio);
    photoY = d.focalPoint.dy - (_panOffsetY * effectiveRatio);
    photoScale = newScale;

    notifyListeners();
  }

  void onGestureEnd(ScaleEndDetails d) {
    if (isLocked) return;
    _pushHistory(); // Simpan posisi saat jari diangkat
  }

  // Kontrol Opacity dan Tampilan
  void setOpacity(double val) {
    opacity = val;
    notifyListeners();
  }

  void toggleGrayScale() {
    isGrayscale = !isGrayscale;
    notifyListeners();
  }

  void toggleLock() {
    isLocked = !isLocked;
    notifyListeners();
  }

  void toggleToolbar() {
    toolbarVisible = !toolbarVisible;
    notifyListeners();
  }

  // Undo / Redo / Reset
  void _pushHistory() {
    _undoStack.add(PhotoState(x: photoX, y: photoY, scale: photoScale));
    _redoStack.clear();
  }

  void undo() {
    if (_undoStack.length <= 1) return;
    _redoStack.add(_undoStack.removeLast());
    final s = _undoStack.last;
    photoX = s.x;
    photoY = s.y;
    photoScale = s.scale;
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    final s = _redoStack.removeLast();
    _undoStack.add(s);
    photoX = s.x;
    photoY = s.y;
    photoScale = s.scale;
    notifyListeners();
  }

  void resetToDefault() {
    photoX = _defaultX;
    photoY = _defaultY;
    photoScale = _defaultScale;
    _undoStack.clear();
    _redoStack.clear();
    _pushHistory();
    notifyListeners();
  }

  void setSaving(bool value) {
    isSaving = value;
    notifyListeners();
  }
}
