import 'dart:convert';

/// One note of the "My Notes" list (Lab 11). It is saved as JSON.
class NoteItem {
  NoteItem({
    required this.id,
    required this.title,
    required this.dateText,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String dateText;
  bool isCompleted;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dateText': dateText,
      'isCompleted': isCompleted,
    };
  }

  /// Missing or wrong-typed fields get safe defaults instead of crashing.
  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      dateText: json['dateText']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true,
    );
  }

  /// The whole list as ONE JSON text (this is what SharedPreferences stores).
  static String encodeList(List<NoteItem> notes) {
    return jsonEncode(notes.map((note) => note.toJson()).toList());
  }

  /// Reads the saved JSON text. Missing, broken or unexpected data gives an
  /// empty list; single broken items are skipped.
  static List<NoteItem> decodeList(String? text) {
    if (text == null || text.isEmpty) return [];
    try {
      final data = jsonDecode(text);
      if (data is! List) return [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(NoteItem.fromJson)
          .where((note) => note.id.isNotEmpty)
          .toList();
    } on FormatException {
      return [];
    }
  }
}
