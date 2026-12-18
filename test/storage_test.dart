import 'package:autumn_pages/models/note_item.dart';
import 'package:autumn_pages/models/reading_moment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NoteItem JSON (LW11)', () {
    test('a list survives encode -> decode', () {
      final notes = [
        NoteItem(id: '1', title: 'Read Abai Zholy', dateText: '1 Dec'),
        NoteItem(id: '2', title: 'Buy tea', dateText: '2 Dec', isCompleted: true),
      ];
      final decoded = NoteItem.decodeList(NoteItem.encodeList(notes));
      expect(decoded.length, 2);
      expect(decoded[1].isCompleted, isTrue);
      expect(decoded[0].title, 'Read Abai Zholy');
    });

    test('broken or missing data gives an empty list', () {
      expect(NoteItem.decodeList(null), isEmpty);
      expect(NoteItem.decodeList('not json'), isEmpty);
    });
  });

  group('ReadingMoment JSON (LW13)', () {
    test('moment with GPS survives encode -> decode', () {
      final moment = ReadingMoment(
        id: '1',
        imagePath: '/data/moment_1.jpg',
        caption: 'Rainy day',
        createdAt: DateTime(2026, 11, 28, 14, 5),
        latitude: 43.238949,
        longitude: 76.889709,
      );
      final decoded = ReadingMoment.decodeList(ReadingMoment.encodeList([moment]));
      expect(decoded.single.caption, 'Rainy day');
      expect(decoded.single.hasLocation, isTrue);
      expect(decoded.single.createdAt, DateTime(2026, 11, 28, 14, 5));
    });

    test('moment WITHOUT GPS is valid (GPS is optional)', () {
      final moment = ReadingMoment(
        id: '2',
        imagePath: '/data/moment_2.jpg',
        caption: '',
        createdAt: DateTime(2026, 11, 28),
      );
      final decoded = ReadingMoment.decodeList(ReadingMoment.encodeList([moment]));
      expect(decoded.single.hasLocation, isFalse);
      expect(decoded.single.latitude, isNull);
    });

    test('broken data gives an empty list', () {
      expect(ReadingMoment.decodeList('oops'), isEmpty);
      expect(ReadingMoment.decodeList('{"a":1}'), isEmpty);
    });
  });
}
