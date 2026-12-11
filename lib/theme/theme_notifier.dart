import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The key used to persist the theme choice in SharedPreferences.
const _kThemeKey = 'isDarkMode';

/// [ThemeNotifier] is the single source of truth for the current [ThemeMode].
///
/// It extends [ValueNotifier<ThemeMode>] so:
///   - Any widget wrapped in [ValueListenableBuilder] rebuilds automatically
///     when the theme changes.
///   - No extra state-management package is required.
///
/// Usage:
///   // Read current mode
///   ThemeNotifier.of(context).value
///
///   // Toggle from anywhere
///   ThemeNotifier.of(context).toggle()
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier(super.initial);

  // ── Factory: load persisted preference ────────────────────────────────────
  /// Call this **before** [runApp] to pre-load the saved preference.
  /// Returns a [ThemeNotifier] initialised to the stored value (defaults to
  /// dark mode if nothing has been saved yet).
  static Future<ThemeNotifier> load() async {
    final prefs = await SharedPreferences.getInstance();
    // Default to dark mode when the key is absent (first launch).
    final isDark = prefs.getBool(_kThemeKey) ?? true;
    return ThemeNotifier(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  // ── Convenience getters ────────────────────────────────────────────────────
  bool get isDark => value == ThemeMode.dark;

  // ── Toggle and persist ─────────────────────────────────────────────────────
  /// Flips the theme and immediately writes the new preference to disk.
  Future<void> toggle() async {
    value = isDark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kThemeKey, isDark);
  }

  /// Sets an explicit [ThemeMode] and persists it.
  Future<void> setMode(ThemeMode mode) async {
    value = mode;
    final prefs = await SharedPreferences.getInstance();
    // Persist as isDark=true for dark, isDark=false for light/system.
    // System is stored as false (light-leaning default).
    await prefs.setBool(_kThemeKey, mode == ThemeMode.dark);
  }

  // ── Static accessor ────────────────────────────────────────────────────────
  /// Walks the widget tree to find the nearest [_ThemeNotifierScope] and
  /// returns its [ThemeNotifier].  Throws if called outside the scope.
  static ThemeNotifier of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_ThemeNotifierScope>();
    assert(
      scope != null,
      'ThemeNotifier.of() called outside a ThemeNotifierScope.',
    );
    return scope!.notifier!;
  }
}

// ── InheritedNotifier wrapper ─────────────────────────────────────────────────
/// Puts [ThemeNotifier] into the widget tree so any descendant can call
/// [ThemeNotifier.of(context)] without prop-drilling.
///
/// [InheritedNotifier] automatically rebuilds dependents whenever
/// [ThemeNotifier.value] changes, so no manual [notifyListeners] wiring needed.
class ThemeNotifierScope extends StatelessWidget {
  final ThemeNotifier notifier;
  final Widget child;

  const ThemeNotifierScope({
    super.key,
    required this.notifier,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return _ThemeNotifierScope(notifier: notifier, child: child);
  }
}

class _ThemeNotifierScope extends InheritedNotifier<ThemeNotifier> {
  const _ThemeNotifierScope({required super.notifier, required super.child});

  @override
  bool updateShouldNotify(_ThemeNotifierScope old) => notifier != old.notifier;
}
