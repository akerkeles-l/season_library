import 'package:flutter/material.dart';

import '../models/book.dart';
import '../models/mood.dart';
import '../models/season.dart';
import '../theme/season_palette.dart';
import '../widgets/all_books_collection_card.dart';
import '../widgets/book_list_tile.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/featured_book_card.dart';
import '../widgets/mood_card.dart';
import '../widgets/responsive_center.dart';
import '../widgets/season_collection_card.dart';
import '../widgets/season_intro_card.dart';
import '../widgets/season_selector.dart';
import '../widgets/section_header.dart';

/// Home tab: greeting, seasonal hero, four seasonal collections,
/// recommendations for the selected season, mood collections and a few
/// popular books. Search and genre filters live in the Library tab.
///
/// It is a StatefulWidget only because of the selected mood (`_selectedMoodId`).
/// The selected season is owned by the app (see main.dart), because it also
/// changes the accent colours of the whole app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.books,
    required this.moods,
    required this.season,
    required this.onSeasonChanged,
    required this.userName,
    required this.favoriteIds,
    required this.showPrices,
    required this.onToggleFavorite,
    required this.onOpenBook,
    required this.onOpenLibrary,
    required this.onOpenExplore,
    required this.onOpenCart,
    required this.onOpenProfile,
  });

  final List<Book> books;
  final List<Mood> moods;
  final Season season;
  final ValueChanged<Season> onSeasonChanged;
  final String userName;
  final Set<String> favoriteIds;
  final bool showPrices;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<Book> onOpenBook;

  /// Switches to the Library tab. `null` means "All Books".
  final ValueChanged<Season?> onOpenLibrary;
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedMoodId; // null = no mood chosen

  List<Book> get _seasonBooks =>
      widget.books.where((b) => b.season == widget.season).toList();

  /// Books of the chosen mood, from ALL four seasons.
  List<Book> get _moodBooks => widget.books
      .where((b) => b.moodIds.contains(_selectedMoodId))
      .toList();

  Widget _favoriteButton(Book book) {
    final isFavorite = widget.favoriteIds.contains(book.id);
    return IconButton(
      tooltip: isFavorite ? 'Remove from saved' : 'Save book',
      onPressed: () => widget.onToggleFavorite(book.id),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: context.palette.terracotta,
      ),
    );
  }

  Widget _bookTile(Book book) {
    return BookListTile(
      book: book,
      onTap: () => widget.onOpenBook(book),
      showPrice: widget.showPrices,
      trailing: _favoriteButton(book),
    );
  }

  /// Four seasons + "All Books": 2 per row on phones, 5 in a row on wide screens.
  Widget _buildSeasonCollections() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final wide = constraints.maxWidth >= 900;
        final columns = wide ? 5 : 2;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final season in Season.values)
              SizedBox(
                width: cardWidth,
                child: SeasonCollectionCard(
                  season: season,
                  bookCount:
                      widget.books.where((b) => b.season == season).length,
                  onTap: () => widget.onOpenLibrary(season),
                ),
              ),
            SizedBox(
              width: wide ? cardWidth : constraints.maxWidth,
              child: AllBooksCollectionCard(
                bookCount: widget.books.length,
                onTap: () => widget.onOpenLibrary(null),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildExploreTile() {
    final p = context.palette;
    return Material(
      color: p.creamLight,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: const Key('explore_tile'),
        borderRadius: BorderRadius.circular(16),
        onTap: widget.onOpenExplore,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.beige),
          ),
          child: Row(
            children: [
              Icon(Icons.travel_explore, color: p.terracotta, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Explore online',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      'Discover books from Open Library.',
                      style: TextStyle(fontSize: 12, color: p.coffee),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, size: 18, color: p.coffee),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final p = context.palette;
    final featured = _seasonBooks.where((b) => b.isFeatured).toList();
    final popular = widget.books.where((b) => b.isPopular).take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Autumn Pages'),
        actions: [
          IconButton(
            tooltip: 'Profile & settings',
            icon: const Icon(Icons.person_outline),
            onPressed: widget.onOpenProfile,
          ),
          CartBadgeButton(onPressed: widget.onOpenCart),
        ],
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // ---------- Greeting ----------
            Text('Hello, ${widget.userName}', style: textTheme.headlineMedium),
            const SizedBox(height: 2),
            Text(
              'A seasonal library for every mood, every season, '
              'and every moment.',
              style: textTheme.bodyMedium?.copyWith(color: p.coffee),
            ),
            const SizedBox(height: 16),

            // ---------- Seasonal hero ----------
            SeasonSelector(
              selected: widget.season,
              onSelected: widget.onSeasonChanged,
            ),
            const SizedBox(height: 14),
            SeasonIntroCard(season: widget.season),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => widget.onOpenLibrary(widget.season),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text('Open ${widget.season.label} in Library'),
              ),
            ),

            // ---------- Four seasonal collections ----------
            const SectionHeader(
              title: 'Seasonal Collections',
              subtitle: 'Ten books for every season.',
            ),
            _buildSeasonCollections(),

            // ---------- Recommendations for the selected season ----------
            SectionHeader(
              title: '${widget.season.label} recommendations',
              subtitle: 'Picked for this season',
            ),
            SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featured.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final book = featured[index];
                  return SizedBox(
                    width: 150,
                    child: FeaturedBookCard(
                      book: book,
                      isFavorite: widget.favoriteIds.contains(book.id),
                      onTap: () => widget.onOpenBook(book),
                      onFavorite: () => widget.onToggleFavorite(book.id),
                    ),
                  );
                },
              ),
            ),

            // ---------- Mood collections ----------
            const SectionHeader(
              title: 'Pick a mood',
              subtitle: 'Books from every season for how you feel',
            ),
            SizedBox(
              height: 136,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.moods.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final mood = widget.moods[index];
                  final selected = mood.id == _selectedMoodId;
                  return SizedBox(
                    width: 150,
                    child: MoodCard(
                      mood: mood,
                      selected: selected,
                      onTap: () => setState(
                        () => _selectedMoodId = selected ? null : mood.id,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_selectedMoodId != null) ...[
              SectionHeader(
                title: 'Mood picks (${_moodBooks.length})',
                trailing: TextButton(
                  onPressed: () => setState(() => _selectedMoodId = null),
                  child: const Text('Clear'),
                ),
              ),
              AdaptiveList(children: _moodBooks.map(_bookTile).toList()),
            ],

            // ---------- Popular ----------
            const SectionHeader(title: 'Popular right now'),
            AdaptiveList(children: popular.map(_bookTile).toList()),

            // ---------- Explore ----------
            const SizedBox(height: 20),
            _buildExploreTile(),
          ],
        ),
      ),
    );
  }
}
