import 'package:flutter/foundation.dart';
import '../resep_repository.dart';

class UserModel extends ChangeNotifier {
  bool _isLoggedIn = true;
  String _name = 'Chef Rahma';
  String _email = 'rahma@foodlens.ai';
  String _role = 'Sous Chef Rumahan';
  int _scanCount = 8;
  int _cookedCount = 5;
  final Set<String> _favoriteTitles = {};
  final List<Resep> _favoriteRecipes = [];

  bool get isLoggedIn => _isLoggedIn;
  String get name => _name;
  String get email => _email;
  String get role => _role;
  int get scanCount => _scanCount;
  int get cookedCount => _cookedCount;
  List<Resep> get favoriteRecipes => _favoriteRecipes;

  bool isFavorite(Resep resep) {
    return _favoriteTitles.contains(resep.judul);
  }

  void toggleFavorite(Resep resep) {
    if (_favoriteTitles.contains(resep.judul)) {
      _favoriteTitles.remove(resep.judul);
      _favoriteRecipes.removeWhere((r) => r.judul == resep.judul);
    } else {
      _favoriteTitles.add(resep.judul);
      _favoriteRecipes.insert(0, resep);
    }
    notifyListeners();
  }

  void incrementScan() {
    _scanCount++;
    notifyListeners();
  }

  void incrementCooked() {
    _cookedCount++;
    notifyListeners();
  }

  void login({required String name, required String email}) {
    _isLoggedIn = true;
    _name = name.isNotEmpty ? name : 'Chef Pengguna';
    _email = email.isNotEmpty ? email : 'user@foodlens.ai';
    _role = 'Chef Pemula';
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _name = 'Tamu';
    _email = 'tamu@foodlens.ai';
    _role = 'Mode Tamu';
    notifyListeners();
  }
}
