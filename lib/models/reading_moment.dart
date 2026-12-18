import 'dart:convert';

/// One entry of the Reading Moments diary (LW13).
/// The photo itself is a file in the app's documents folder; here we only keep
/// its path, plus the caption, the time and the optional GPS position.
class ReadingMoment {
  ReadingMoment({
    required this.id,
    required this.imagePath,
    required this.caption,
    required this.createdAt,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String imagePath;
  final String caption;
  final DateTime createdAt;

  /// null when the user did not add a location (GPS is optional).
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'caption': caption,
      'createdAt': createdAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Missing or wrong-typed fields get safe defaults instead of crashing.
  factory ReadingMoment.fromJson(Map<String, dynamic> json) {
    final lat = json['latitude'];
    final lon = json['longitude'];
    return ReadingMoment(
      id: json['id']?.toString() ?? '',
      imagePath: json['imagePath']?.toString() ?? '',
      caption: json['caption']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      latitude: lat is num ? lat.toDouble() : null,
      longitude: lon is num ? lon.toDouble() : null,
    );
  }

  static String encodeList(List<ReadingMoment> moments) {
    return jsonEncode(moments.map((m) => m.toJson()).toList());
  }

  static List<ReadingMoment> decodeList(String? text) {
    if (text == null || text.isEmpty) return [];
    try {
      final data = jsonDecode(text);
      if (data is! List) return [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(ReadingMoment.fromJson)
          .where((m) => m.id.isNotEmpty && m.imagePath.isNotEmpty)
          .toList();
    } on FormatException {
      return [];
    }
  }
}
