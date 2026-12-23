import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_lens/main.dart';
import 'package:food_lens/core/icons.dart';
import 'package:food_lens/providers/scan_provider.dart';
import 'package:food_lens/resep_repository.dart';
import 'package:food_lens/bahan_scanner.dart';
import 'package:food_lens/widgets/recipe_image.dart';

void main() {
  testWidgets('FoodLensApp smoke test', (WidgetTester tester) async {
    expect(PhosphorIcons.house.fontFamily, 'PhosphorRegular');
    expect(PhosphorIcons.houseFill.fontFamily, 'PhosphorFill');
    await tester.pumpWidget(const FoodLensApp());
    expect(find.byType(FoodLensApp), findsOneWidget);
  });

  test('ResepRepository loads dataset and parses gambar field', () {
    final raw = File('assets/data/resep_dengan_foto.json').readAsStringSync();
    final repo = ResepRepository();
    repo.loadFromString(raw);
    expect(repo.allRecipes.length, 15009);
    expect(repo.allRecipes.first.gambar, isNotNull);
    expect(repo.allRecipes.first.gambar, startsWith('http'));
    final recs = repo.recommend(['telur', 'bawang merah', 'ayam']);
    expect(recs, isNotEmpty);
    final tahuRecs = repo.recommend(['tahu']);
    expect(tahuRecs, isNotEmpty);
    final cumiRecs = repo.search('', kategori: 'cumi');
    expect(cumiRecs, isNotEmpty);

    // Test schema dengan field gambar (URL valid, null, dan kosong)
    repo.loadFromString('''[
      {
        "judul": "Ayam Woku Manado",
        "kategori": "ayam",
        "suka": 12,
        "url": "https://cookpad.com/id/resep/4473027",
        "bahan": ["ayam", "bawang merah"],
        "bahan_yolo": ["daging_ayam", "bawang_merah"],
        "gambar": "https://example.com/ayam.jpg"
      },
      {
        "judul": "Telur Dadar",
        "kategori": "telur",
        "suka": 5,
        "url": "https://cookpad.com/id/resep/123",
        "bahan": ["telur"],
        "bahan_yolo": ["telur"],
        "gambar": null
      }
    ]''');
    expect(repo.allRecipes.length, 2);
    expect(repo.allRecipes[0].gambar, 'https://example.com/ayam.jpg');
    expect(repo.allRecipes[1].gambar, isNull);
  });

  testWidgets('RecipeImage renders fallback when imageUrl is null or empty',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              RecipeImage(imageUrl: null, kategori: 'ayam', height: 100),
              RecipeImage(imageUrl: '', kategori: 'ikan', height: 100),
            ],
          ),
        ),
      ),
    );
    expect(find.text('🍗'), findsOneWidget);
    expect(find.text('🐟'), findsOneWidget);
  });

  test('ScanProvider manages ingredients and updates recommendations', () {
    final raw = File('assets/data/resep_dengan_foto.json').readAsStringSync();
    final repo = ResepRepository()..loadFromString(raw);
    final provider = ScanProvider(scanner: BahanScanner(), repo: repo);

    expect(provider.selectedIngredients, isEmpty);
    expect(provider.recommendedRecipes, isEmpty);

    provider.addIngredient('ayam');
    expect(provider.selectedIngredients, contains('ayam'));
    expect(provider.recommendedRecipes, isNotEmpty);

    provider.setCategory('Ayam');
    expect(provider.filteredRecipes, isNotEmpty);

    provider.clearIngredients();
    expect(provider.selectedIngredients, isEmpty);
    expect(provider.recommendedRecipes, isEmpty);
  });
}
