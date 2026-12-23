import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../bahan_scanner.dart';
import '../resep_repository.dart';

class ScanProvider extends ChangeNotifier {
  final BahanScanner scanner;
  final ResepRepository repo;
  final ImagePicker _picker;

  ScanProvider({
    required this.scanner,
    required this.repo,
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker();

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  List<ScanResult> _detectedIngredients = [];
  final Set<String> _selectedIngredients = {};
  bool _isLoading = false;
  String? _errorMessage;
  List<Rekomendasi> _recommendedRecipes = [];
  String _selectedCategory = 'Semua';

  XFile? get selectedImage => _selectedImage;
  Uint8List? get selectedImageBytes => _selectedImageBytes;
  List<ScanResult> get detectedIngredients =>
      List.unmodifiable(_detectedIngredients);
  Set<String> get selectedIngredients => Set.unmodifiable(_selectedIngredients);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Rekomendasi> get recommendedRecipes =>
      List.unmodifiable(_recommendedRecipes);
  String get selectedCategory => _selectedCategory;

  List<Rekomendasi> get filteredRecipes {
    if (_selectedCategory == 'Semua') return _recommendedRecipes;
    return _recommendedRecipes
        .where((h) =>
            h.resep.kategori.toLowerCase() == _selectedCategory.toLowerCase())
        .toList();
  }

  /// Memilih gambar dari kamera atau galeri.
  Future<bool> pickImage(ImageSource source) async {
    _errorMessage = null;
    try {
      final foto = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );
      if (foto == null) return false;

      _selectedImage = foto;
      _selectedImageBytes = await foto.readAsBytes();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengambil gambar: $e';
      notifyListeners();
      return false;
    }
  }

  /// Memulai proses deteksi bahan makanan dari gambar yang sudah dipilih.
  Future<List<ScanResult>> detectIngredients() async {
    if (_selectedImage == null) {
      _errorMessage = 'Silakan pilih gambar terlebih dahulu.';
      notifyListeners();
      return [];
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await scanner.scanAllPath(_selectedImage!.path);
      _detectedIngredients = results;

      if (results.isEmpty) {
        _errorMessage =
            'Bahan tidak dikenali. Coba ambil foto lebih dekat dengan pencahayaan lebih jelas.';
      } else {
        // Otomatis memperbarui rekomendasi jika ada bahan terdeteksi
        for (final r in results) {
          _selectedIngredients.add(r.bahan.trim().toLowerCase());
        }
        _updateRecommendations();
      }
      return results;
    } catch (e) {
      _errorMessage = 'Kendala saat mendeteksi gambar: $e';
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menggabungkan pemilihan gambar dan proses deteksi dalam satu alur.
  Future<List<ScanResult>> scanAndDetect(ImageSource source) async {
    final picked = await pickImage(source);
    if (!picked) return [];
    return detectIngredients();
  }

  void applyDetectedSelection(List<ScanResult> chosen) {
    for (final item in chosen) {
      final normal = item.bahan.trim().toLowerCase();
      if (normal.isNotEmpty) {
        _selectedIngredients.add(normal);
      }
    }
    _updateRecommendations();
    notifyListeners();
  }

  void addIngredient(String namaBahan) {
    final normal = namaBahan.trim().toLowerCase();
    if (normal.isEmpty) return;
    _selectedIngredients.add(normal);
    _updateRecommendations();
    notifyListeners();
  }

  void removeIngredient(String namaBahan) {
    _selectedIngredients.remove(namaBahan);
    _updateRecommendations();
    notifyListeners();
  }

  void clearIngredients() {
    _selectedIngredients.clear();
    _recommendedRecipes = [];
    _detectedIngredients = [];
    _selectedImage = null;
    _selectedImageBytes = null;
    _errorMessage = null;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _updateRecommendations() {
    _recommendedRecipes = repo.recommend(_selectedIngredients, k: 30);
  }
}
