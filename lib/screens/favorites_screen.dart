import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_themes.dart';
import 'book_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final List<String> favoriteIds;
  final void Function(String) onToggleFavorite;

  const FavoritesScreen({
    super.key,
    required this.favoriteIds,
    required this.onToggleFavorite,
  });

  Color _parseColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold   = isDark ? AppColors.gold : AppColors.goldDeep;

    final favorites =
        sampleBooks.where((b) => favoriteIds.contains(b.id)).toList();
    final int itemCount = favorites.isEmpty ? 2 : favorites.length + 1;

    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: itemCount,
        itemBuilder: (context, index) {

          // ── Header ────────────────────────────────────────────
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [AppColors.goldLight, AppColors.gold],
                    ).createShader(b),
                    child: const Text(
                      'Favorites',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white, // masked
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    favorites.isEmpty
                        ? 'Books you love will appear here.'
                        : '${favorites.length} book${favorites.length == 1 ? '' : 's'} saved',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.4),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          // ── Empty state ───────────────────────────────────────
          if (favorites.isEmpty) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_outline_rounded,
                      size: 64, color: cs.onSurface.withValues(alpha: 0.12)),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.35),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the ♥ on any book to save it here.',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.25),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          // ── Book row ──────────────────────────────────────────
          final book = favorites[index - 1];

          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookDetailsScreen(
                    book: book,
                    isFavorite: true,
                    onToggleFavorite: () => onToggleFavorite(book.id),
                  ),
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: cs.surface,
                  border: Border.all(color: cs.outline),
                ),
                child: Row(
                  children: [
                    // Cover
                    Container(
                      width: 72,
                      height: 90,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(14)),
                        color: _parseColor(book.coverColor),
                      ),
                      child: Center(
                        child: Icon(Icons.menu_book_rounded,
                            size: 28,
                            color: Colors.white.withValues(alpha: 0.15)),
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            book.author,
                            style: TextStyle(
                              color: cs.onSurface.withValues(alpha: 0.45),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.star_rounded,
                                  color: gold, size: 13),
                              const SizedBox(width: 3),
                              Text(
                                book.rating.toStringAsFixed(1),
                                style: TextStyle(
                                  color: gold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  book.genre,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: cs.onSurface.withValues(alpha: 0.3),
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () => onToggleFavorite(book.id),
                      icon: const Icon(Icons.favorite_rounded,
                          color: Colors.redAccent, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
