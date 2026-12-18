import 'package:flutter/material.dart';

/// Where a book is on the reader's journey. A book with no status is simply
/// "not on a reading list" (we store that as `null` in a Map, see AppShell).
enum ReadingStatus { wantToRead, reading, finished }

extension ReadingStatusInfo on ReadingStatus {
  String get label {
    switch (this) {
      case ReadingStatus.wantToRead:
        return 'Want to Read';
      case ReadingStatus.reading:
        return 'Currently Reading';
      case ReadingStatus.finished:
        return 'Finished';
    }
  }

  IconData get icon {
    switch (this) {
      case ReadingStatus.wantToRead:
        return Icons.bookmark_add_outlined;
      case ReadingStatus.reading:
        return Icons.auto_stories_outlined;
      case ReadingStatus.finished:
        return Icons.check_circle_outline;
    }
  }
}
