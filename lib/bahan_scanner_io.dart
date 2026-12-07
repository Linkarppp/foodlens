import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class ScanResult {
  final String label, bahan;
  final double prob;
  ScanResult(this.label, this.bahan, this.prob);
}

class BahanScanner {
  static const _size = 224;
  // Harus sama dengan LABEL_KE_BAHAN di notebook 2
  static const labelKeBahan = {
    'Bawang Merah': 'bawang merah',
    'Bawang Putih': 'bawang putih',
    'Cabai': 'cabai merah',
    'Daging Ayam': 'ayam',
    'Tahu': 'tahu',
    'Telur': 'telur',
    'Tempe': 'tempe',
    'Tomat': 'tomat',
  };

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool isLoaded = false;
  String? loadError;

  Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/model/label_kelas.json');
      _labels = List<String>.from(jsonDecode(raw));
      _interpreter =
          await Interpreter.fromAsset('assets/model/model_bahan.tflite');
      isLoaded = true;
    } catch (e) {
      loadError = e.toString();
      isLoaded = false;
      debugPrint('Warning: Model TFLite tidak dapat dimuat di platform ini: $e');
    }
  }

  Future<ScanResult?> scanPath(String path, {double ambang = 0.6}) {
    return scan(File(path), ambang: ambang);
  }

  Future<ScanResult?> scan(File file, {double ambang = 0.6}) async {
    if (!isLoaded || _interpreter == null) {
      throw Exception(
        loadError ??
            'Model scanner AI belum siap atau pustaka native TFLite tidak didukung di platform ini.',
      );
    }
    var gambar = img.decodeImage(await file.readAsBytes());
    if (gambar == null) return null;
    gambar = img.bakeOrientation(gambar); // koreksi rotasi foto HP
    final kecil = img.copyResize(gambar, width: _size, height: _size);

    final input = [
      List.generate(
        _size,
        (y) => List.generate(_size, (x) {
          final p = kecil.getPixel(x, y);
          return [p.r.toDouble(), p.g.toDouble(), p.b.toDouble()];
        }),
      )
    ];
    final output = [List.filled(_labels.length, 0.0)];
    _interpreter!.run(input, output);

    final probs = output[0];
    var best = 0;
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > probs[best]) best = i;
    }
    if (probs[best] < ambang) return null; // model kurang yakin
    final label = _labels[best];
    return ScanResult(label, labelKeBahan[label]!, probs[best]);
  }
}
