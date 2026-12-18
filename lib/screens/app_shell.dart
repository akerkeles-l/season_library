import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cubits/auth_cubit.dart';
import '../data/book_repository.dart';
import '../models/book.dart';
import '../models/mood.dart';
import '../models/reading_status.dart';
import '../models/season.dart';
import '../providers/cart_provider.dart';
import '../providers/shelf_provider.dart';
import '../theme/app_theme.dart';
import 'api_books_screen.dart';
import 'book_details_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'login_screen.dart';
import 'moments_screen.dart';
import 'notes_screen.dart';
import 'profile_screen.dart';
import 'shelf_screen.dart';

/// Profile and Saved Books are NOT tabs. They open on top of the current tab
/// (the bottom bar stays) and the AppBar back arrow closes them.
enum _ExtraPage { profile, savedBooks }

/// The main screen: a bottom navigation bar with four tabs
/// (Home, Library, Explore, Moments).
///
/// This widget owns favorites, reading statuses and a few settings.
/// The cart is shared through CartProvider so every screen uses the same list.
/// The selected season and dark mode live above MaterialApp in main.dart,
/// because they change the theme of the whole app.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.season,
    required this.onSeasonChanged,
    required this.prefs,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final Season season;
  final ValueChanged<Season> onSeasonChanged;
  final SharedPreferences prefs;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final BookRepository _repository = const LocalBookRepository();
  late final List<Book> _books;
  late final List<Mood> _moods;

  ShelfProvider get _shelf => context.read<ShelfProvider>();
  Set<String> get _favoriteIds => _shelf.favorites;
  Map<String, ReadingStatus> get _statuses => _shelf.statuses;
  // Keeps the actual Book available for undo, including demo arrivals.
  final Map<String, Book> _knownBooks = {};
  List<Book> get _shelfBooks => {
    for (final book in _books) book.id: book,
    for (final book in _shelf.books) book.id: book,
    for (final book in context.read<CartProvider>().items) book.id: book,
  }.values.toList();

  bool _showPrices = true;

  late String _userName;

  int _tabIndex = 0;
  bool _exploreOpened = false; // the Explore tab loads from the internet only when first opened
  _ExtraPage? _extraPage;

  // Home asks the Library to show one season (see LibraryScreen.seasonRequest).
  Season? _librarySeason;
  int _libraryRequest = 0;

  @override
  void initState() {
    super.initState();
    _books = _repository.getAllBooks();
    _moods = _repository.getMoods();
    _reloadUserName();
  }

  /// LW11: the saved display name, or "Guest User".
  void _reloadUserName() {
    final saved = widget.prefs.getString(NotesScreen.nameKey)?.trim() ?? '';
    _userName = saved.isEmpty ? 'Guest User' : saved;
  }

  // ---------- state changes ----------

  Book? _findBook(String id) {
    for (final book in _shelfBooks) {
      if (book.id == id) return book;
    }
    return _knownBooks[id];
  }

  void _toggleFavorite(String bookId) {
    final book = _findBook(bookId);
    if (book == null) return;
    _knownBooks[bookId] = book;
    _shelf.toggleFavorite(book);
  }

  void _setStatus(String bookId, ReadingStatus? status) {
    final book = _findBook(bookId);
    if (book == null) return;
    _knownBooks[bookId] = book;
    _shelf.setStatus(book, status);
  }

  void _toggleCart(String bookId) {
    final book = _findBook(bookId);
    if (book != null) context.read<CartProvider>().toggle(book);
  }

  Set<String> get _cartIds =>
      context.read<CartProvider>().items.map((book) => book.id).toSet();

  void _setShowPrices(bool value) => setState(() => _showPrices = value);

  int _countStatus(ReadingStatus status) =>
      _statuses.values.where((s) => s == status).length;

  // ---------- navigation ----------

  void _selectTab(int index) {
    setState(() {
      _tabIndex = index;
      _extraPage = null;
      if (index == 2) _exploreOpened = true;
    });
  }

  /// Home -> Library tab, optionally with one season selected.
  void _openLibrary(Season? season) {
    setState(() {
      _librarySeason = season;
      _libraryRequest++;
      _tabIndex = 1;
      _extraPage = null;
    });
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  /// Opens the details screen with the COMPLETE Book object.
  /// The details page uses the colours of the book's own season.
  void _openBook(Book book) {
    _knownBooks[book.id] = book;
    final page = Theme(
      data: AppTheme.forSeason(book.season, dark: widget.isDarkMode),
      child: BookDetailsScreen(
        book: book,
        initialFavorite: _favoriteIds.contains(book.id),
        initialStatus: _statuses[book.id],
        initialInCart: _cartIds.contains(book.id),
        onToggleFavorite: () => _toggleFavorite(book.id),
        onStatusChanged: (status) => _setStatus(book.id, status),
        onToggleCart: () => context.read<CartProvider>().toggle(book),
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => page),
    );
  }

  /// LW11: username + notes saved in SharedPreferences.
  Future<void> _openNotes() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NotesScreen(prefs: widget.prefs)),
    );
    if (!mounted) return;
    setState(_reloadUserName); // the name may have changed
  }

  /// LW12: the login screen (AuthCubit).
  Future<void> _openLogin() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(prefs: widget.prefs)),
    );
    if (!mounted) return;
    setState(_reloadUserName); // a successful login saved the name
  }

  Future<void> _logout() async {
    context.read<AuthCubit>().logout();
    await widget.prefs.remove(NotesScreen.nameKey);
    if (!mounted) return;
    setState(_reloadUserName); // back to "Guest User"
  }

  // ---------- extra pages (Profile, Saved Books) ----------

  Widget _buildExtraPage(_ExtraPage page) {
    switch (page) {
      case _ExtraPage.profile:
        return ProfileScreen(
          userName: _userName,
          season: widget.season,
          showPrices: _showPrices,
          savedCount: _favoriteIds.length,
          readingCount: _countStatus(ReadingStatus.reading),
          finishedCount: _countStatus(ReadingStatus.finished),
          cartCount: context.watch<CartProvider>().itemCount,
          onLogin: _openLogin,
          onLogout: _logout,
          onSeasonChanged: widget.onSeasonChanged,
          isDarkMode: widget.isDarkMode,
          onDarkModeChanged: widget.onDarkModeChanged,
          onOpenNotes: _openNotes,
          onOpenSavedBooks: () =>
              setState(() => _extraPage = _ExtraPage.savedBooks),
          onShowPricesChanged: _setShowPrices,
          onBack: () => setState(() => _extraPage = null),
        );
      case _ExtraPage.savedBooks:
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => _extraPage = _ExtraPage.profile),
            ),
            title: const Text('Saved Books'),
          ),
          body: ShelfScreen(
            books: _shelfBooks,
            favoriteIds: _favoriteIds,
            statuses: _statuses,
            cartIds: _cartIds,
            showPrices: _showPrices,
            onOpenBook: _openBook,
            onToggleFavorite: _toggleFavorite,
            onSetStatus: _setStatus,
            onToggleCart: _toggleCart,
            onBrowseBooks: () => _openLibrary(null),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<CartProvider>(); // rebuild when the cart changes
    context.watch<ShelfProvider>();
    final extra = _extraPage;

    return PopScope(
      // The system back button closes Profile / Saved Books first.
      canPop: extra == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() {
            _extraPage =
                extra == _ExtraPage.savedBooks ? _ExtraPage.profile : null;
          });
        }
      },
      child: Scaffold(
        // IndexedStack keeps every tab alive, so the Library filters and the
        // Moments form are still there when you come back to a tab.
        body: extra != null
            ? _buildExtraPage(extra)
            : IndexedStack(
                index: _tabIndex,
                children: [
                  HomeScreen(
                    books: _books,
                    moods: _moods,
                    season: widget.season,
                    onSeasonChanged: widget.onSeasonChanged,
                    userName: _userName,
                    favoriteIds: _favoriteIds,
                    showPrices: _showPrices,
                    onToggleFavorite: _toggleFavorite,
                    onOpenBook: _openBook,
                    onOpenLibrary: _openLibrary,
                    onOpenExplore: () => _selectTab(2),
                    onOpenCart: _openCart,
                    onOpenProfile: () =>
                        setState(() => _extraPage = _ExtraPage.profile),
                  ),
                  LibraryScreen(
                    books: _books,
                    onOpenBook: _openBook,
                    onOpenCart: _openCart,
                    selectedSeason: _librarySeason,
                    seasonRequest: _libraryRequest,
                  ),
                  _exploreOpened
                      ? const ApiBooksScreen()
                      : const SizedBox.shrink(),
                  MomentsScreen(prefs: widget.prefs, onOpenCart: _openCart),
                ],
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_books_outlined),
              selectedIcon: Icon(Icons.library_books),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.travel_explore),
              selectedIcon: Icon(Icons.travel_explore),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.photo_camera_outlined),
              selectedIcon: Icon(Icons.photo_camera),
              label: 'Moments',
            ),
          ],
        ),
      ),
    );
  }
}
