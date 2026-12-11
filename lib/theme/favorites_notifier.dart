import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kFavoritesKey = 'favorite_book_ids';

/// Persisted, reactive set of favourite book IDs.
///
/// Follows the same [ValueNotifier] + [InheritedNotifier] pattern as
/// [ThemeNotifier] and [UserSession] so any widget in the tree can call
/// [FavoritesNotifier.of(context)] without prop-drilling.
///
/// The underlying value is an *immutable copy* — every mutation creates a new
/// [Set] and calls [notifyListeners], which causes dependents to rebuild.
class FavoritesNotifier extends ValueNotifier<Set<String>> {
  FavoritesNotifier(super.initial);

  // ── Factory ───────────────────────────────────────────────────────────────
  static Future<FavoritesNotifier> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_kFavoritesKey) ?? [];
    return FavoritesNotifier(Set<String>.from(stored));
  }

  // ── Accessors ─────────────────────────────────────────────────────────────

  bool isFavorite(String bookId) => value.contains(bookId);

  int get count => value.length;

  // ── Mutators ──────────────────────────────────────────────────────────────

  /// Adds [bookId] if absent, removes it if present.
  /// Returns `true` when the book is now a favourite, `false` when removed.
  Future<bool> toggle(String bookId) async {
    final next = Set<String>.from(value);
    final added = next.add(bookId); // add returns false when already present
    if (!added) next.remove(bookId);
    value = next;
    await _persist();
    return added;
  }

  Future<void> add(String bookId) async {
    if (value.contains(bookId)) return;
    value = Set<String>.from(value)..add(bookId);
    await _persist();
  }

  Future<void> remove(String bookId) async {
    if (!value.contains(bookId)) return;
    value = Set<String>.from(value)..remove(bookId);
    await _persist();
  }

  Future<void> clear() async {
    value = {};
    await _persist();
  }

  // ── Persistence ───────────────────────────────────────────────────────────
  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFavoritesKey, value.toList());
  }

  // ── Static accessor ───────────────────────────────────────────────────────
  static FavoritesNotifier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FavoritesScope>();
    assert(
      scope != null,
      'FavoritesNotifier.of() called outside a FavoritesScope.',
    );
    return scope!.notifier!;
  }
}

// ── Scope widget ──────────────────────────────────────────────────────────────

class FavoritesScope extends StatelessWidget {
  final FavoritesNotifier notifier;
  final Widget child;

  const FavoritesScope({
    super.key,
    required this.notifier,
    required this.child,
  });

  @override
  Widget build(BuildContext context) =>
      _FavoritesScope(notifier: notifier, child: child);
}

class _FavoritesScope extends InheritedNotifier<FavoritesNotifier> {
  const _FavoritesScope({required super.notifier, required super.child});

  @override
  bool updateShouldNotify(_FavoritesScope old) => notifier != old.notifier;
}
