import 'package:flutter_test/flutter_test.dart';
import 'package:food_lens/main.dart';
import 'package:food_lens/core/icons.dart';

void main() {
  testWidgets('FoodLensApp smoke test', (WidgetTester tester) async {
    expect(PhosphorIcons.house.fontFamily, 'PhosphorRegular');
    expect(PhosphorIcons.houseFill.fontFamily, 'PhosphorFill');
    await tester.pumpWidget(const FoodLensApp());
    expect(find.byType(FoodLensApp), findsOneWidget);
  });
}
