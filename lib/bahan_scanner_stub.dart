class ScanResult {
  final String label, bahan;
  final double prob;
  ScanResult(this.label, this.bahan, this.prob);
}

class BahanScanner {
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

  bool isLoaded = false;
  String? loadError =
      'Pemindai AI TFLite tidak tersedia di browser/Web. Gunakan perangkat Android/iOS atau pilih bahan secara manual.';

  Future<void> load() async {
    isLoaded = false;
  }

  Future<ScanResult?> scanPath(String path, {double ambang = 0.25}) async {
    throw UnsupportedError(loadError!);
  }

  Future<List<ScanResult>> scanAllPath(String path, {double ambang = 0.25}) async {
    throw UnsupportedError(loadError!);
  }

  Future<ScanResult?> scan(dynamic file, {double ambang = 0.25}) async {
    throw UnsupportedError(loadError!);
  }

  Future<List<ScanResult>> scanAll(dynamic file, {double ambang = 0.25}) async {
    throw UnsupportedError(loadError!);
  }
}
