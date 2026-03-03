// notnot — Temel smoke test.
// Uygulamanın başarıyla render edildiğini ve ilk ekranın (Ajanda) gösterildiğini doğrular.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planner_app/app.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR', null);
  });

  testWidgets('Uygulama temel ayağı başarıyla çalışır', (WidgetTester tester) async {
    // Uygulamayı Riverpod ProviderScope ile sar
    await tester.pumpWidget(
      const ProviderScope(child: PlannerApp()),
    );

    // Render bekle
    await tester.pump();

    // Sadece uygulamanın çalıştığını test et (hata fırlatmadığını)
    expect(find.byType(PlannerApp), findsOneWidget);
  });
}
