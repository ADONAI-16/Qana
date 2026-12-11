import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kNameKey = 'user_display_name';

/// Holds the signed-in user's display name and persists it to
/// [SharedPreferences], following the same pattern as [ThemeNotifier].
///
/// The value is the full name as entered during account creation (e.g.
/// "Leul Regassa").  Use [firstName] to get only the first component.
///
/// Access anywhere in the tree:
///   UserSession.of(context).firstName
///   UserSession.of(context).setName('Leul Regassa')
class UserSession extends ValueNotifier<String> {
  UserSession(super.initial);

  // ── Factory ───────────────────────────────────────────────────────────────
  static Future<UserSession> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_kNameKey) ?? '';
    return UserSession(name);
  }

  // ── Accessors ─────────────────────────────────────────────────────────────

  /// The full registered name, e.g. "Leul Regassa".
  String get fullName => value;

  /// The first non-empty word from [fullName], e.g. "Leul".
  /// Falls back to an empty string when no name has been saved.
  String get firstName {
    final parts = value.trim().split(RegExp(r'\s+'));
    return parts.firstWhere((p) => p.isNotEmpty, orElse: () => '');
  }

  // ── Mutators ──────────────────────────────────────────────────────────────

  /// Persists [name] and notifies listeners.
  Future<void> setName(String name) async {
    value = name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNameKey, value);
  }

  /// Clears the stored name (e.g. on sign-out).
  Future<void> clear() async {
    value = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kNameKey);
  }

  // ── Static accessor ───────────────────────────────────────────────────────
  static UserSession of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<_UserSessionScope>();
    assert(scope != null,
        'UserSession.of() called outside a UserSessionScope.');
    return scope!.notifier!;
  }
}

// ── Scope widget ──────────────────────────────────────────────────────────────

class UserSessionScope extends StatelessWidget {
  final UserSession session;
  final Widget child;

  const UserSessionScope({
    super.key,
    required this.session,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => _UserSessionScope(
        notifier: session,
        child: child,
      );
}

class _UserSessionScope extends InheritedNotifier<UserSession> {
  const _UserSessionScope({
    required super.notifier,
    required super.child,
  });

  @override
  bool updateShouldNotify(_UserSessionScope old) =>
      notifier != old.notifier;
}
