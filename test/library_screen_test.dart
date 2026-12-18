import 'package:autumn_pages/data/sample_books.dart';
import 'package:autumn_pages/models/season.dart';
import 'package:autumn_pages/providers/cart_provider.dart';
import 'package:autumn_pages/screens/library_screen.dart';
import 'package:autumn_pages/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget _app() {
  return ChangeNotifierProvider(
    create: (_) => CartProvider(),
    child: MaterialApp(
      theme: AppTheme.forSeason(Season.autumn),
      home: LibraryScreen(
        books: sampleBooks,
        onOpenBook: (_) {},
        onOpenCart: () {},
      ),
    ),
  );
}

void main() {
  testWidgets('LW8: list view, grid toggle and swipe delete with UNDO',
      (tester) async {
    await tester.pumpWidget(_app());

    // List view is a ListView (separated).
    expect(find.byKey(const Key('catalog_list')), findsOneWidget);
    expect(find.text('Ақбілек'), findsWidgets); // tile title + generated cover

    // Swipe right-to-left deletes the book...
    await tester.drag(find.text('Ақбілек').first, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Ақбілек'), findsNothing);

    // ...and UNDO brings it back.
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Ақбілек'), findsWidgets);

    // Grid / list toggle.
    await tester.tap(find.byTooltip('Show grid'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('catalog_grid')), findsOneWidget);
    expect(find.byKey(const Key('catalog_list')), findsNothing);
  });

  testWidgets('search by author filters the catalog', (tester) async {
    await tester.pumpWidget(_app());

    await tester.enterText(find.byType(TextField), 'Tartt');
    await tester.pumpAndSettle();

    expect(find.text('The Secret History'), findsWidgets);
    expect(find.text('Ақбілек'), findsNothing);
    expect(find.text('1 book'), findsOneWidget);
  });

  testWidgets('nothing found shows an empty state with Clear filters',
      (tester) async {
    await tester.pumpWidget(_app());

    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.pumpAndSettle();
    expect(find.text('No books match'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('40 books'), findsOneWidget);
  });

  testWidgets('season chip shows only that season', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.widgetWithText(ChoiceChip, 'Winter'));
    await tester.pumpAndSettle();

    expect(find.text('10 books'), findsOneWidget);
  });

  testWidgets('pull to refresh adds a demo book and Reset removes it',
      (tester) async {
    await tester.pumpWidget(_app());

    await tester.fling(
        find.byKey(const Key('catalog_list')), const Offset(0, 400), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.textContaining('(New #41)'), findsWidgets);
    expect(find.text('41 books'), findsOneWidget);

    await tester.tap(find.byTooltip('Reset catalog'));
    await tester.pumpAndSettle();
    expect(find.textContaining('(New #41)'), findsNothing);
    expect(find.text('40 books'), findsOneWidget);
  });
}
