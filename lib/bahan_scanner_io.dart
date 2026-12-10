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
  bool _isNchw = false;
  bool isLoaded = false;
  String? loadError;

  Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/model/label_kelas.json');
      _labels = List<String>.from(jsonDecode(raw));
      _interpreter = await Interpreter.fromAsset('assets/model/best.tflite');
      final inputShape = _interpreter!.getInputTensor(0).shape;
      if (inputShape.length == 4) {
        if (inputShape[1] == 3 && inputShape[2] > 3) {
          // Format NCHW: [1, 3, H, W]
          _isNchw = true;
          _inputSize = inputShape[2];
        } else if (inputShape[3] == 3 && inputShape[1] > 3) {
          // Format NHWC: [1, H, W, 3]
          _isNchw = false;
          _inputSize = inputShape[1];
        }
      }
      debugPrint(
        'YOLO loaded: inputShape=$inputShape (nchw=$_isNchw, size=$_inputSize), outputShape=${_interpreter!.getOutputTensor(0).shape}, labels=${_labels.length}',
      );
      isLoaded = true;
    } catch (e) {
      loadError = e.toString();
      isLoaded = false;
      debugPrint('Warning: Model TFLite tidak dapat dimuat di platform ini: $e');
    }
  }

  Future<ScanResult?> scanPath(String path, {double ambang = 0.25}) {
    return scan(File(path), ambang: ambang);
  }

  Future<List<ScanResult>> scanAllPath(String path, {double ambang = 0.25}) {
    return scanAll(File(path), ambang: ambang);
  }

  /// Resize gambar dengan letterbox (menjaga rasio aspek + padding abu-abu 114)
  /// sesuai standar preprocessing Ultralytics YOLO.
  img.Image _letterbox(img.Image src, int targetSize) {
    final scale = targetSize / (src.width > src.height ? src.width : src.height);
    final newW = (src.width * scale).round().clamp(1, targetSize);
    final newH = (src.height * scale).round().clamp(1, targetSize);
    final resized = img.copyResize(src, width: newW, height: newH);

    final canvas = img.Image(width: targetSize, height: targetSize);
    img.fill(canvas, color: img.ColorRgb8(114, 114, 114));
    final offsetX = ((targetSize - newW) / 2).round();
    final offsetY = ((targetSize - newH) / 2).round();
    img.compositeImage(canvas, resized, dstX: offsetX, dstY: offsetY);
    return canvas;
  }

  Future<ScanResult?> scan(File file, {double ambang = 0.25}) async {
    final all = await scanAll(file, ambang: ambang);
    return all.isEmpty ? null : all.first;
  }

  Future<List<ScanResult>> scanAll(File file, {double ambang = 0.25}) async {
    if (!isLoaded || _interpreter == null) {
      throw Exception(
        loadError ??
            'Model scanner AI belum siap atau pustaka native TFLite tidak didukung di platform ini.',
      );
    }
    var gambar = img.decodeImage(await file.readAsBytes());
    if (gambar == null) return [];
    gambar = img.bakeOrientation(gambar);
    final kecil = _letterbox(gambar, _inputSize);

    // Bangun tensor input sesuai layout model: NCHW [1, 3, H, W] atau NHWC [1, H, W, 3]
    final Object input;
    if (_isNchw) {
      final rPlane = List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) => kecil.getPixel(x, y).rNormalized.toDouble(),
        ),
      );
      final gPlane = List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) => kecil.getPixel(x, y).gNormalized.toDouble(),
        ),
      );
      final bPlane = List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) => kecil.getPixel(x, y).bNormalized.toDouble(),
        ),
      );
      input = [
        [rPlane, gPlane, bPlane],
      ];
    } else {
      input = [
        List.generate(
          _inputSize,
          (y) => List.generate(_inputSize, (x) {
            final p = kecil.getPixel(x, y);
            return [
              p.rNormalized.toDouble(),
              p.gNormalized.toDouble(),
              p.bNormalized.toDouble(),
            ];
          }),
        )
      ];
    }

    final outShape = _interpreter!.getOutputTensor(0).shape;
    final numClasses = _labels.length;
    final maxPerClass = List<double>.filled(numClasses, 0.0);

    if (outShape.length == 3) {
      final d1 = outShape[1];
      final d2 = outShape[2];
      final output = [
        List.generate(d1, (_) => List.filled(d2, 0.0)),
      ];
      _interpreter!.run(input, output);

      if (d1 == 4 + numClasses) {
        // Layout standar Ultralytics: [1, 4 + numClasses, numBoxes]
        for (var box = 0; box < d2; box++) {
          for (var c = 0; c < numClasses; c++) {
            final score = output[0][4 + c][box];
            if (score > maxPerClass[c]) maxPerClass[c] = score;
          }
        }
      } else if (d2 == 4 + numClasses) {
        // Layout transposed: [1, numBoxes, 4 + numClasses]
        for (var box = 0; box < d1; box++) {
          for (var c = 0; c < numClasses; c++) {
            final score = output[0][box][4 + c];
            if (score > maxPerClass[c]) maxPerClass[c] = score;
          }
        }
      } else {
        final boxes = d2 > d1 ? d2 : d1;
        final channels = d2 > d1 ? d1 : d2;
        final startC = channels > numClasses ? channels - numClasses : 0;
        for (var box = 0; box < boxes; box++) {
          for (var c = 0; c < numClasses && (startC + c) < channels; c++) {
            final score =
                d2 > d1 ? output[0][startC + c][box] : output[0][box][startC + c];
            if (score > maxPerClass[c]) maxPerClass[c] = score;
          }
        }
      }
    } else if (outShape.length == 2) {
      final output = [List.filled(numClasses, 0.0)];
      _interpreter!.run(input, output);
      final probs = output[0];
      for (var i = 0; i < probs.length && i < numClasses; i++) {
        maxPerClass[i] = probs[i];
      }
    }

    final results = <ScanResult>[];
    for (var c = 0; c < numClasses; c++) {
      final prob = maxPerClass[c].clamp(0.0, 1.0);
      if (prob >= ambang) {
        final rawLabel = _labels[c];
        final bahan = labelKeBahan[rawLabel] ?? rawLabel.replaceAll('_', ' ');
        final displayLabel = _formatDisplayLabel(rawLabel);
        results.add(ScanResult(displayLabel, bahan, prob));
      }
    }
    results.sort((a, b) => b.prob.compareTo(a.prob));

    debugPrint(
      'YOLO scanAll: outShape=$outShape, detected=${results.map((r) => "${r.label}:${(r.prob * 100).round()}%").toList()}',
    );
    return results;
  }

  static String _formatDisplayLabel(String raw) {
    return raw
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}
