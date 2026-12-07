class ScanResult {
  final String label, bahan;
  final double prob;
  ScanResult(this.label, this.bahan, this.prob);
}

class BahanScanner {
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

  bool isLoaded = false;
  String? loadError =
      'Pemindai AI TFLite tidak tersedia di browser/Web. Gunakan perangkat Android/iOS atau pilih bahan secara manual.';

  Future<void> load() async {
    isLoaded = false;
  }

  Future<ScanResult?> scanPath(String path, {double ambang = 0.6}) async {
    throw UnsupportedError(loadError!);
  }

  Future<ScanResult?> scan(dynamic file, {double ambang = 0.6}) async {
    throw UnsupportedError(loadError!);
  }
}
