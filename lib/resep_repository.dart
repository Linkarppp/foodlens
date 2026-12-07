import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const pantry = {'garam', 'gula', 'air', 'penyedap', 'minyak goreng', 'merica'};

class Resep {
  final String judul, kategori, url;
  final int loves;
  final List<String> bahan, bahanAsli, langkah;
  final Set<String> inti; // bahan tanpa pantry
  Resep(Map<String, dynamic> j)
      : judul = j['judul'],
        kategori = j['kategori'],
        url = j['url'],
        loves = j['loves'],
        bahan = List<String>.from(j['bahan']),
        bahanAsli = List<String>.from(j['bahan_asli']),
        langkah = List<String>.from(j['langkah']),
        inti = List<String>.from(j['bahan']).toSet().difference(pantry);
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
    final raw = await rootBundle.loadString('assets/data/resep_app.json');
    List<dynamic> list;
    try {
      list = await compute(_parse, raw); // supaya UI tidak macet
    } catch (_) {
      list = jsonDecode(raw) as List<dynamic>;
    }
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
        .map((e) => e.toLowerCase().trim())
        .where((b) => !pantry.contains(b))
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
