import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme/app_themes.dart';
import '../theme/favorites_notifier.dart';
import 'book_details_screen.dart';
import 'profile_screen.dart';

const _bgDeep = Color(0xFF0F0D0B);
const _surfaceCard = Color(0xFF1C1915);
const _textSub = Color(0xFF9A8C7B);
const _gold = AppColors.gold;
const _goldLight = AppColors.goldLight;

class HomeScreen extends StatefulWidget {
  final List<String> selectedGenres;
  const HomeScreen({super.key, this.selectedGenres = const []});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Listen to FavoritesNotifier so the whole scaffold rebuilds when
    // favorites change — keeping tab icons, counts, and grids in sync.
    final favNotifier = FavoritesNotifier.of(context);

    return ValueListenableBuilder<Set<String>>(
      valueListenable: favNotifier,
      builder: (context, favoriteIds, _) {
        return Theme(
          data: Theme.of(context).copyWith(
            scaffoldBackgroundColor: _bgDeep,
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Color(0xFF151210),
              selectedItemColor: _gold,
              unselectedItemColor: _textSub,
              selectedLabelStyle: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(fontSize: 10),
              elevation: 0,
              type: BottomNavigationBarType.fixed,
            ),
          ),
          child: Scaffold(
            backgroundColor: _bgDeep,
            body: IndexedStack(
              index: _navIndex,
              children: [
                _HomeTab(
                  selectedGenres: widget.selectedGenres,
                  favoriteIds: favoriteIds,
                  favNotifier: favNotifier,
                  onDiscover: () => setState(() => _navIndex = 1),
                ),
                _DiscoverTab(
                  favoriteIds: favoriteIds,
                  favNotifier: favNotifier,
                ),
                _LibraryTab(
                  favoriteIds: favoriteIds,
                  favNotifier: favNotifier,
                  onDiscover: () => setState(() => _navIndex = 1),
                ),
                const ProfileScreen(),
              ],
            ),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _navIndex,
              onTap: (i) => setState(() => _navIndex = i),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.explore_outlined),
                  activeIcon: Icon(Icons.explore_rounded),
                  label: 'Discover',
                ),
                // Library badge shows count when > 0
                BottomNavigationBarItem(
                  icon: _LibraryIcon(
                    count: favoriteIds.length,
                    active: _navIndex == 2,
                  ),
                  label: 'Library',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Library icon with optional badge showing favourite count.
class _LibraryIcon extends StatelessWidget {
  final int count;
  final bool active;
  const _LibraryIcon({required this.count, required this.active});

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      active ? Icons.local_library_rounded : Icons.local_library_outlined,
      color: active ? _gold : _textSub,
    );
    if (count == 0) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -6,
          top: -4,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: _gold,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
            child: Text(
              count > 99 ? '99+' : '$count',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────── HOME TAB ─────────────────────

class _HomeTab extends StatelessWidget {
  final List<String> selectedGenres;
  final Set<String> favoriteIds;
  final FavoritesNotifier favNotifier;
  final VoidCallback onDiscover;

  const _HomeTab({
    required this.selectedGenres,
    required this.favoriteIds,
    required this.favNotifier,
    required this.onDiscover,
  });

  @override
  Widget build(BuildContext context) {
    final preferred =
        sampleBooks.where((b) => selectedGenres.contains(b.genre)).toList()
          ..sort((a, b) => b.rating.compareTo(a.rating));

    final heroBook = preferred.isNotEmpty
        ? preferred.first
        : sampleBooks.isNotEmpty
        ? sampleBooks.first
        : null;

    final genres = sampleBooks.map((b) => b.genre).toSet().toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── Top bar ────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [_goldLight, _gold],
                    ).createShader(b),
                    child: const Text(
                      'QaNa.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: _gold,
                    size: 25,
                  ),
                ],
              ),
            ),
          ),

          // ── Greeting ───────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR NEXT CHAPTER STARTS HERE',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Good evening, Leul.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'A familiar language. A thousand new worlds.',
                    style: TextStyle(color: _textSub, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // ── Hero banner ────────────────────────────────────
          if (heroBook != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () =>
                      _openBook(context, heroBook, favoriteIds, favNotifier),
                  child: Container(
                    height: 245,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: _parseColor(heroBook.coverColor),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/featured_bg.jpg'),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Color(0x99000000),
                          BlendMode.darken,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _gold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'ቃና ORIGINALS',
                            style: TextStyle(
                              color: _goldLight,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Discover your next\nfavorite story.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          heroBook.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: _goldLight,
                              size: 17,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              heroBook.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: _goldLight,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // ── Genre chips ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Browse by genre',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onDiscover,
                    child: const Text(
                      'Discover all',
                      style: TextStyle(color: _gold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final genre in genres)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        backgroundColor: _surfaceCard,
                        side: BorderSide(color: _gold.withValues(alpha: 0.2)),
                        label: Text(
                          genre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: onDiscover,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Popular stories ────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 14),
              child: Text(
                'Popular stories',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _BookRow(
              books: sampleBooks,
              favoriteIds: favoriteIds,
              favNotifier: favNotifier,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
}

// ───────────────────── DISCOVER TAB ─────────────────────

class _DiscoverTab extends StatefulWidget {
  final Set<String> favoriteIds;
  final FavoritesNotifier favNotifier;

  const _DiscoverTab({required this.favoriteIds, required this.favNotifier});

  @override
  State<_DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<_DiscoverTab> {
  final _searchController = TextEditingController();
  String _activeGenre = 'All stories';

  List<String> get _genres => [
    'All stories',
    ...sampleBooks.map((b) => b.genre).toSet(),
  ];

  List<Book> get _filteredBooks {
    final q = _searchController.text.trim().toLowerCase();
    return sampleBooks.where((b) {
      final matchesGenre =
          _activeGenre == 'All stories' || b.genre == _activeGenre;
      final matchesSearch =
          q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.genre.toLowerCase().contains(q);
      return matchesGenre && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final books = _filteredBooks;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EXPLORE THE WORLD OF ቃና',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Discover stories.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Find the story that speaks to you.',
                    style: TextStyle(color: _textSub, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search title, author, or genre...',
                      hintStyle: const TextStyle(color: _textSub, fontSize: 12),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: _gold,
                      ),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: _textSub,
                              ),
                            ),
                      filled: true,
                      fillColor: _surfaceCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final genre in _genres)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(genre),
                        selected: genre == _activeGenre,
                        onSelected: (_) => setState(() => _activeGenre = genre),
                        selectedColor: _gold,
                        backgroundColor: _surfaceCard,
                        side: BorderSide(
                          color: genre == _activeGenre
                              ? _gold
                              : Colors.white.withValues(alpha: 0.08),
                        ),
                        labelStyle: TextStyle(
                          color: genre == _activeGenre
                              ? Colors.black
                              : Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        showCheckmark: false,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 14),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Explore stories',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${books.length} found',
                    style: const TextStyle(color: _textSub, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          if (books.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off_rounded, color: _textSub, size: 45),
                    SizedBox(height: 12),
                    Text(
                      'No stories found',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Try another search or genre.',
                      style: TextStyle(color: _textSub, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _BookGridCard(
                    book: books[i],
                    isFavorite: widget.favoriteIds.contains(books[i].id),
                    onToggleFavorite: () =>
                        widget.favNotifier.toggle(books[i].id),
                  ),
                  childCount: books.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.57,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
}

// ───────────────────── LIBRARY TAB ─────────────────────

class _LibraryTab extends StatelessWidget {
  final Set<String> favoriteIds;
  final FavoritesNotifier favNotifier;
  final VoidCallback onDiscover;

  const _LibraryTab({
    required this.favoriteIds,
    required this.favNotifier,
    required this.onDiscover,
  });

  @override
  Widget build(BuildContext context) {
    final books = sampleBooks.where((b) => favoriteIds.contains(b.id)).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── Header ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR PERSONAL COLLECTION',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'My Library',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'The stories you want to keep close.',
                    style: TextStyle(color: _textSub, fontSize: 13),
                  ),
                  const SizedBox(height: 22),
                  // Stats banner
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _gold.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: _gold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            color: _gold,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saved stories',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Your favourite reads in one place.',
                                style: TextStyle(color: _textSub, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        // Live count
                        Text(
                          '${books.length}',
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                books.isEmpty ? 'Your bookshelf is waiting' : 'Your favourites',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          // ── Empty state ────────────────────────────────────
          if (books.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
                child: Column(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _surfaceCard,
                        border: Border.all(color: _gold.withValues(alpha: 0.2)),
                      ),
                      child: const Icon(
                        Icons.favorite_outline_rounded,
                        color: _gold,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Your favourite stories will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap the ♥ on any story to save it.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textSub,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      onPressed: onDiscover,
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Explore stories'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          // ── Filled grid ────────────────────────────────────
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, i) {
                  final book = books[i];
                  return _FavoriteGridCard(
                    book: book,
                    onRemove: () => favNotifier.remove(book.id),
                  );
                }, childCount: books.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.57,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }
}

// ───────────────────── FAVOURITE GRID CARD ─────────────────────
//
// Used in the Library tab. Shows a remove (heart-filled) button
// that instantly removes the book from favorites.

class _FavoriteGridCard extends StatelessWidget {
  final Book book;
  final VoidCallback onRemove;

  const _FavoriteGridCard({required this.book, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _openBookById(context, book),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: _parseColor(book.coverColor),
                borderRadius: BorderRadius.circular(13),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Dark bottom gradient
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SizedBox(
                      height: 90,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0x88000000)],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Center(
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: Color(0x33FFFFFF),
                      size: 52,
                    ),
                  ),
                  // Remove button (filled heart → tap removes)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.5),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onRemove,
                        child: const Padding(
                          padding: EdgeInsets.all(7),
                          child: Icon(
                            Icons.favorite_rounded,
                            color: Colors.redAccent,
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Title overlay
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 12,
                    child: Text(
                      book.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          book.author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _textSub, fontSize: 11),
        ),
        const SizedBox(height: 5),
        _Rating(rating: book.rating),
      ],
    );
  }
}

// ───────────────────── SHARED BOOK WIDGETS ─────────────────────

class _BookRow extends StatelessWidget {
  final List<Book> books;
  final Set<String> favoriteIds;
  final FavoritesNotifier favNotifier;

  const _BookRow({
    required this.books,
    required this.favoriteIds,
    required this.favNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 232,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: books.length,
        separatorBuilder: (_, 1) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final book = books[i];
          return SizedBox(
            width: 125,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Cover(
                    book: book,
                    isFavorite: favoriteIds.contains(book.id),
                    favNotifier: favNotifier,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _textSub, fontSize: 11),
                ),
                const SizedBox(height: 4),
                _Rating(rating: book.rating),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BookGridCard extends StatelessWidget {
  final Book book;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _BookGridCard({
    required this.book,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: _Cover(
              book: book,
              isFavorite: isFavorite,
              favNotifier: FavoritesNotifier.of(context),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          book.author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _textSub, fontSize: 11),
        ),
        const SizedBox(height: 5),
        _Rating(rating: book.rating),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  final Book book;
  final bool isFavorite;
  final FavoritesNotifier favNotifier;

  const _Cover({
    required this.book,
    required this.isFavorite,
    required this.favNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openBookById(context, book),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: _parseColor(book.coverColor),
          borderRadius: BorderRadius.circular(13),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 90,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0x88000000)],
                    ),
                  ),
                ),
              ),
            ),
            const Center(
              child: Icon(
                Icons.menu_book_rounded,
                color: Color(0x33FFFFFF),
                size: 52,
              ),
            ),
            Positioned(
              top: 7,
              right: 7,
              child: Material(
                color: Colors.black.withValues(alpha: 0.5),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => favNotifier.toggle(book.id),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite ? Colors.redAccent : Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 12,
              child: Text(
                book.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  final double rating;
  const _Rating({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: _gold, size: 14),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: _gold,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ───────────────────── HELPERS ─────────────────────

/// Opens BookDetailsScreen. Favorite state is read/written from
/// FavoritesNotifier directly — no prop-passing needed.
void _openBookById(BuildContext context, Book book) {
  final favNotifier = FavoritesNotifier.of(context);
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => FavoritesScope(
        notifier: favNotifier,
        child: BookDetailsScreen(
          book: book,
          isFavorite: favNotifier.isFavorite(book.id),
          onToggleFavorite: () => favNotifier.toggle(book.id),
        ),
      ),
    ),
  );
}

/// Legacy helper kept so nothing calling the old signature breaks.
void _openBook(
  BuildContext context,
  Book book,
  Set<String> favoriteIds,
  FavoritesNotifier favNotifier,
) => _openBookById(context, book);

Color _parseColor(String hex) {
  final clean = hex.replaceAll('#', '');
  return Color(int.parse('FF$clean', radix: 16));
}
