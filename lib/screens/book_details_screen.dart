import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_themes.dart';
import '../theme/favorites_notifier.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;
  // These are kept for call-site compatibility but the authoritative state
  // is read from FavoritesNotifier in the tree.
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  // Prefer the notifier when available; fall back to the passed prop.
  bool _localFavorite = false;

  @override
  void initState() {
    super.initState();
    _localFavorite = widget.isFavorite;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sync with the notifier on every dependency change.
    try {
      _localFavorite = FavoritesNotifier.of(context).isFavorite(widget.book.id);
    } catch (_) {
      // FavoritesNotifier not in tree (e.g. in tests) — keep the passed prop.
    }
  }

  Color _parseColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  Future<void> _toggleFavorite() async {
    try {
      final notifier = FavoritesNotifier.of(context);
      await notifier.toggle(widget.book.id);
      if (mounted) {
        setState(() {
          _localFavorite = notifier.isFavorite(widget.book.id);
        });
      }
    } catch (_) {
      // Fallback when notifier is unavailable.
      widget.onToggleFavorite();
      setState(() => _localFavorite = !_localFavorite);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.gold : AppColors.goldDeep;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Hero cover ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.5),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: _toggleFavorite,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.5),
                  ),
                  child: Icon(
                    _localFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: _localFavorite ? Colors.redAccent : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _parseColor(book.coverColor),
                child: Center(
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 100,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ),
          ),

          // ── Book info ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Genre chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: gold.withValues(alpha: 0.12),
                      border: Border.all(color: gold.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      book.genre,
                      style: TextStyle(
                        color: gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Title
                  Text(
                    book.title,
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Author
                  Text(
                    'by ${book.author}',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.5),
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Stats
                  Row(
                    children: [
                      _StatChip(
                        icon: Icons.star_rounded,
                        iconColor: gold,
                        label: book.rating.toStringAsFixed(1),
                        sublabel: 'Rating',
                      ),
                      const SizedBox(width: 12),
                      _StatChip(
                        icon: Icons.menu_book_outlined,
                        iconColor: AppColors.goldLight,
                        label: '${book.pages}',
                        sublabel: 'Pages',
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'About this book',
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    book.description,
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.65),
                      fontSize: 14,
                      height: 1.75,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Read Now button
                  Container(
                    width: double.infinity,
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.goldLight,
                          AppColors.gold,
                          AppColors.goldDark,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gold.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.auto_stories_rounded,
                        color: Colors.black,
                        size: 20,
                      ),
                      label: const Text(
                        'Read Now',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Favorites button
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton.icon(
                      onPressed: _toggleFavorite,
                      icon: Icon(
                        _localFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: gold,
                        size: 20,
                      ),
                      label: Text(
                        _localFavorite
                            ? 'Remove from Favorites'
                            : 'Add to Favorites',
                        style: TextStyle(
                          color: gold,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: gold, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat chip ────────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String sublabel;

  const _StatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                sublabel,
                style: TextStyle(
                  color: cs.onSurface.withValues(alpha: 0.4),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
