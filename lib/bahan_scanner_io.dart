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
  static const int _defaultSize = 640;

  // Pemetaan 25 kelas YOLO (best.tflite) ke nama bahan di ResepRepository
  static const Map<String, String> labelKeBahan = {
    'bawang_bombay': 'bawang bombay',
    'bawang_merah': 'bawang merah',
    'bawang_putih': 'bawang putih',
    'bayam': 'bayam',
    'brokoli': 'brokoli',
    'cabai_merah': 'cabai merah',
    'cumi_cumi': 'cumi',
    'daging': 'daging',
    'daging_ayam': 'ayam',
    'ikan': 'ikan',
    'jagung': 'jagung',
    'jamur': 'jamur',
    'kacang_panjang': 'kacang panjang',
    'kangkung': 'kangkung',
    'kembang_kol': 'kembang kol',
    'kentang': 'kentang',
    'kepiting': 'kepiting',
    'kubis_kol': 'kubis',
    'mentimun': 'mentimun',
    'mie': 'mie',
    'telur': 'telur',
    'terong': 'terong',
    'tomat': 'tomat',
    'udang': 'udang',
    'wortel': 'wortel',
  };

  Interpreter? _interpreter;
  List<String> _labels = [];
  int _inputSize = _defaultSize;
  bool isLoaded = false;
  String? loadError;

  Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/model/label_kelas.json');
      _labels = List<String>.from(jsonDecode(raw));
      _interpreter = await Interpreter.fromAsset('assets/model/best.tflite');
      final inputShape = _interpreter!.getInputTensor(0).shape;
      if (inputShape.length >= 3 && inputShape[1] > 0) {
        _inputSize = inputShape[1];
      }
      isLoaded = true;
    } catch (e) {
      loadError = e.toString();
      isLoaded = false;
      debugPrint('Warning: Model TFLite tidak dapat dimuat di platform ini: $e');
    }
  }

  Future<ScanResult?> scanPath(String path, {double ambang = 0.45}) {
    return scan(File(path), ambang: ambang);
  }

  Future<ScanResult?> scan(File file, {double ambang = 0.45}) async {
    if (!isLoaded || _interpreter == null) {
      throw Exception(
        loadError ??
            'Model scanner AI belum siap atau pustaka native TFLite tidak didukung di platform ini.',
      );
    }
    var gambar = img.decodeImage(await file.readAsBytes());
    if (gambar == null) return null;
    gambar = img.bakeOrientation(gambar);
    final kecil = img.copyResize(gambar, width: _inputSize, height: _inputSize);

    // Input Ultralytics YOLO TFLite: [1, H, W, 3] ternormalisasi 0.0 - 1.0
    final input = [
      List.generate(
        _inputSize,
        (y) => List.generate(_inputSize, (x) {
          final p = kecil.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        }),
      )
    ];

    final outShape = _interpreter!.getOutputTensor(0).shape;
    var bestClass = -1;
    var bestProb = 0.0;

    if (outShape.length == 3) {
      final d1 = outShape[1];
      final d2 = outShape[2];
      final output = [
        List.generate(d1, (_) => List.filled(d2, 0.0)),
      ];
      _interpreter!.run(input, output);

      final numClasses = _labels.length;
      if (d1 == 4 + numClasses) {
        // Layout standar Ultralytics: [1, 4 + numClasses, numBoxes]
        for (var box = 0; box < d2; box++) {
          for (var c = 0; c < numClasses; c++) {
            final score = output[0][4 + c][box];
            if (score > bestProb) {
              bestProb = score;
              bestClass = c;
            }
          }
        }
      } else if (d2 == 4 + numClasses) {
        // Layout transposed: [1, numBoxes, 4 + numClasses]
        for (var box = 0; box < d1; box++) {
          for (var c = 0; c < numClasses; c++) {
            final score = output[0][box][4 + c];
            if (score > bestProb) {
              bestProb = score;
              bestClass = c;
            }
          }
        }
      }
    } else if (outShape.length == 2) {
      // Fallback jika model klasifikasi [1, numClasses]
      final output = [List.filled(_labels.length, 0.0)];
      _interpreter!.run(input, output);
      final probs = output[0];
      for (var i = 0; i < probs.length; i++) {
        if (probs[i] > bestProb) {
          bestProb = probs[i];
          bestClass = i;
        }
      }
    }

    if (bestClass < 0 || bestProb < ambang) return null;
    final rawLabel = _labels[bestClass];
    final bahan = labelKeBahan[rawLabel] ?? rawLabel.replaceAll('_', ' ');
    final displayLabel = _formatDisplayLabel(rawLabel);
    return ScanResult(displayLabel, bahan, bestProb);
  }

  static String _formatDisplayLabel(String raw) {
    return raw
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}
