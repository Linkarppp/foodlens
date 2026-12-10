import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const pantry = {'garam', 'gula', 'air', 'penyedap', 'minyak goreng', 'merica'};

String normalizeBahan(String raw) {
  final s = raw.toLowerCase().trim().replaceAll('_', ' ');
  switch (s) {
    case 'daging ayam':
      return 'ayam';
    case 'cumi cumi':
      return 'cumi';
    case 'kubis kol':
      return 'kubis';
    case 'cabai':
      return 'cabai merah';
    default:
      return s;
  }
}

class Resep {
  final String judul, kategori, url;
  final String? gambar;
  final int loves;
  final List<String> bahan, bahanYolo, bahanAsli, langkah;
  final Set<String> inti; // bahan tanpa pantry

  Resep(Map<String, dynamic> j)
      : judul = (j['judul'] ?? '').toString(),
        kategori = (j['kategori'] ?? '').toString(),
        url = (j['url'] ?? '').toString(),
        gambar = _parseGambar(j['gambar'] ?? j['image']),
        loves = (j['suka'] ?? j['loves'] ?? 0) as int,
        bahan = List<String>.from(j['bahan'] ?? const []),
        bahanYolo = List<String>.from(j['bahan_yolo'] ?? const []),
        bahanAsli = j['bahan_asli'] != null
            ? List<String>.from(j['bahan_asli'])
            : List<String>.from(j['bahan'] ?? const []),
        langkah = j['langkah'] != null
            ? List<String>.from(j['langkah'])
            : const [],
        inti = _buildInti(j);

  static String? _parseGambar(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    if (s.isEmpty || s.toLowerCase() == 'null') return null;
    return s;
  }

  static Set<String> _buildInti(Map<String, dynamic> j) {
    final yolo = List<String>.from(j['bahan_yolo'] ?? const []);
    final rawBahan = List<String>.from(j['bahan'] ?? const []);
    final source = yolo.isNotEmpty ? yolo : rawBahan;
    final result = source
        .map(normalizeBahan)
        .where((b) => b.isNotEmpty && !pantry.contains(b))
        .toSet();

    // Tambahkan bahan non-YOLO umum (seperti tahu/tempe) jika ada di bahan asli
    for (final item in rawBahan) {
      final low = item.toLowerCase();
      if (low.contains('tahu')) result.add('tahu');
      if (low.contains('tempe')) result.add('tempe');
    }
    return result;
  }
}

class Rekomendasi {
  final Resep resep;
  final double kemiripan;
  final List<String> cocok, kurang;
  Rekomendasi(this.resep, this.kemiripan, this.cocok, this.kurang);
}

List<dynamic> _parse(String raw) => jsonDecode(raw); // jalan di isolate

class ResepRepository {
  List<Resep> _data = [];

  List<Resep> get allRecipes => _data;

  Future<void> load() async {
    String raw;
    try {
      raw = await rootBundle.loadString('assets/data/resep_dengan_foto.json');
    } catch (_) {
      raw = await rootBundle.loadString('assets/data/resep.json');
    }
    List<dynamic> list;
    try {
      list = await compute(_parse, raw); // supaya UI tidak macet
    } catch (_) {
      list = jsonDecode(raw) as List<dynamic>;
    }
    _data = list.map((e) => Resep(e as Map<String, dynamic>)).toList();
  }

  void loadFromString(String raw) {
    final list = jsonDecode(raw) as List<dynamic>;
    _data = list.map((e) => Resep(e as Map<String, dynamic>)).toList();
  }

  /// Cari resep berdasarkan teks judul atau bahan
  List<Resep> search(String query, {String kategori = 'Semua', int limit = 40}) {
    final q = query.trim().toLowerCase();
    return _data.where((r) {
      final matchesKat = kategori == 'Semua' ||
          r.kategori.toLowerCase() == kategori.toLowerCase();
      if (!matchesKat) return false;
      if (q.isEmpty) return true;
      return r.judul.toLowerCase().contains(q) ||
          r.bahan.any((b) => b.toLowerCase().contains(q));
    }).take(limit).toList();
  }

  /// k tetangga terdekat berdasarkan jarak Jaccard
  List<Rekomendasi> recommend(Iterable<String> bahanScan, {int k = 5}) {
    final q = bahanScan
        .map(normalizeBahan)
        .where((b) => b.isNotEmpty && !pantry.contains(b))
        .toSet();
    if (q.isEmpty) return [];

    final hasil = <Rekomendasi>[];
    for (final r in _data) {
      final inter = r.inti.intersection(q);
      if (inter.isEmpty) continue;
      final union = r.inti.length + q.length - inter.length;
      hasil.add(Rekomendasi(
        r,
        inter.length / union,
        inter.toList()..sort(),
        r.inti.difference(q).toList()..sort(),
      ));
    }
    hasil.sort((a, b) {
      final c = b.kemiripan.compareTo(a.kemiripan);
      return c != 0 ? c : b.resep.loves.compareTo(a.resep.loves);
    });
    return hasil.take(k).toList();
  }
}
