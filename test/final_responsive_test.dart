import 'package:autumn_pages/data/sample_books.dart';
import 'package:autumn_pages/main.dart';
import 'package:autumn_pages/screens/book_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final size in [const Size(320, 568), const Size(430, 932)]) {
    testWidgets('home, library list/grid and details at ${size.width} dp', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(AutumnPagesApp(prefs: prefs));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Library').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog_list')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Show grid'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('catalog_grid')), findsOneWidget);
      expect(tester.takeException(), isNull);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.pushNamed('narxoz://library/book/${sampleBooks.first.id}');
      await tester.pumpAndSettle();
      expect(find.byType(BookDetailsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
