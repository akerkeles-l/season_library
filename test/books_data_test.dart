import 'package:autumn_pages/data/sample_books.dart';
import 'package:autumn_pages/data/sample_moods.dart';
import 'package:autumn_pages/models/season.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('The 40 curated books', () {
    test('there are exactly 40 books, 10 per season', () {
      expect(sampleBooks.length, 40);
      for (final season in Season.values) {
        final count = sampleBooks.where((b) => b.season == season).length;
        expect(count, 10, reason: '${season.label} must have 10 books');
      }
    });

    test('ids are unique and every book has a title and an author', () {
      final ids = sampleBooks.map((b) => b.id).toSet();
      expect(ids.length, 40);
      for (final book in sampleBooks) {
        expect(book.title.trim(), isNotEmpty);
        expect(book.author.trim(), isNotEmpty);
        expect(book.synopsis.trim(), isNotEmpty);
      }
    });

    test('language is Kazakh, Russian or English', () {
      for (final book in sampleBooks) {
        expect(['Kazakh', 'Russian', 'English'], contains(book.language));
      }
    });

    test('mood ids point to real moods', () {
      final moodIds = sampleMoods.map((m) => m.id).toSet();
      for (final book in sampleBooks) {
        expect(book.moodIds, isNotEmpty);
        for (final id in book.moodIds) {
          expect(moodIds, contains(id), reason: '${book.title} uses $id');
        }
      }
    });

    test('no invented ratings, reviews or page counts', () {
      for (final book in sampleBooks) {
        expect(book.hasRating, isFalse);
        expect(book.reviews, isEmpty);
        expect(book.pages, 0);
      }
    });

    test('there are six global moods', () {
      expect(sampleMoods.length, 6);
    });
  });
}
