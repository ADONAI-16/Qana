import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_themes.dart';
import 'home_screen.dart';

class _GenreMeta {
  final String name;
  final IconData icon;
  final Color accent;
  const _GenreMeta(this.name, this.icon, this.accent);
}

const List<_GenreMeta> _allGenres = [
  _GenreMeta(Genre.sciFi,      Icons.rocket_launch_rounded,   Color(0xFF2E7D5E)),
  _GenreMeta(Genre.fantasy,    Icons.auto_fix_high_rounded,   Color(0xFF6A3FA0)),
  _GenreMeta(Genre.historical, Icons.account_balance_rounded, Color(0xFF7A5230)),
  _GenreMeta(Genre.romance,    Icons.favorite_rounded,         Color(0xFF9C3060)),
  _GenreMeta(Genre.mystery,    Icons.manage_search_rounded,   Color(0xFF1A4A6A)),
  _GenreMeta(Genre.mythology,  Icons.bolt_rounded,            Color(0xFF7A5A10)),
  _GenreMeta(Genre.literary,   Icons.menu_book_rounded,       Color(0xFF2A5A5A)),
  _GenreMeta(Genre.adventure,  Icons.terrain_rounded,         Color(0xFF3A6020)),
];

const int _minSelection = 3;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final Set<String> _selected = {};

  bool get _canContinue => _selected.length >= _minSelection;

  void _toggle(String genre) {
    setState(() {
      _selected.contains(genre)
          ? _selected.remove(genre)
          : _selected.add(genre);
    });
  }

  void _continue() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(selectedGenres: _selected.toList()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs      = Theme.of(context).colorScheme;
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final gold    = isDark ? AppColors.gold : AppColors.goldDeep;
    final remaining = _minSelection - _selected.length;

    return Scaffold(
      backgroundColor: const Color(0xFF151612),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step indicator dots
                  Row(
                    children: List.generate(3, (i) => Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: i == 0 ? 24 : 8,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: i == 0
                            ? gold
                            : cs.onSurface.withValues(alpha: 0.15),
                      ),
                    )),
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'STEP 1 OF 1',
                    style: TextStyle(
                      color: gold.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.2,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Choose your\nfavorite genres.',
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      _canContinue
                          ? 'Your QaNa library is taking shape. Choose more or continue.'
                          : 'Select at least $_minSelection genres to personalize your library.'
                            '${remaining > 0 ? ' ($remaining more)' : ''}',
                      key: ValueKey(_canContinue),
                      style: TextStyle(
                        color: cs.onSurface.withValues(alpha: 0.65),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Genre grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.65,
                ),
                itemCount: _allGenres.length,
                itemBuilder: (context, i) {
                  final meta   = _allGenres[i];
                  final picked = _selected.contains(meta.name);
                  return _GenreChip(
                    meta: meta,
                    selected: picked,
                    onTap: () => _toggle(meta.name),
                  );
                },
              ),
            ),

            // Bottom CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                children: [
                  if (_selected.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: gold.withValues(alpha: 0.12),
                          border: Border.all(color: gold.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '${_selected.length} genre${_selected.length == 1 ? '' : 's'} selected',
                          style: TextStyle(
                            color: gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: _canContinue ? 1.0 : 0.35,
                    child: Container(
                      width: double.infinity,
                      height: 58,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.goldLight,
                            AppColors.gold,
                            AppColors.goldDark
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: _canContinue
                            ? [
                                BoxShadow(
                                  color: gold.withValues(alpha: 0.38),
                                  blurRadius: 22,
                                  offset: const Offset(0, 8),
                                )
                              ]
                            : [],
                      ),
                      child: ElevatedButton(
                        onPressed: _canContinue ? _continue : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Build my library',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final _GenreMeta meta;
  final bool selected;
  final VoidCallback onTap;

  const _GenreChip({
    required this.meta,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected
              ? meta.accent.withValues(alpha: 0.85)
              : const Color(0xFF1D1E19),
          border: Border.all(
            color: selected ? meta.accent : cs.outline,
            width: selected ? 1.5 : 1.0,
          ),
          boxShadow: const[],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.2)
                      : meta.accent.withValues(alpha: 0.18),
                ),
                child: Icon(
                  meta.icon,
                  size: 18,
                  color: selected ? Colors.white : meta.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  meta.name,
                  style: TextStyle(
                    color: selected ? Colors.white : cs.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
