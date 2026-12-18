import '../models/book.dart';
import '../models/mood.dart';
import 'sample_books.dart';
import 'sample_moods.dart';

/// The app asks a "repository" for data and does not care where it comes from.
///
/// TODAY:  [LocalBookRepository] returns the hard-coded sample lists.
/// LATER:  an `ApiBookRepository` could call a REST API (http package), or a
///         `DatabaseBookRepository` could read SQLite/Hive/Firebase, and the
///         screens would not need to change.
///
/// The methods are synchronous here to keep the beginner code simple. A real
/// network version would return `Future<List<Book>>` and the shell would load
/// it in `initState` (or a BLoC) while showing a loading indicator.
abstract class BookRepository {
  List<Book> getAllBooks();
  List<Mood> getMoods();
}

class LocalBookRepository implements BookRepository {
  const LocalBookRepository();

  @override
  List<Book> getAllBooks() => sampleBooks;

  @override
  List<Mood> getMoods() => sampleMoods;
}
