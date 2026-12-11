import 'package:flutter/material.dart';

// ─── Password strength levels ─────────────────────────────────────────────────

enum PasswordStrength { none, weak, fair, strong }

/// Evaluates a password against the app's strength rules.
///
/// Rules:
///   - [PasswordStrength.none]   → empty string
///   - [PasswordStrength.weak]   → letters only (A-Z / a-z), any length
///   - [PasswordStrength.fair]   → letters + at least one digit
///   - [PasswordStrength.strong] → letters + at least one digit
///                                 + at least one special char (@#$!%)
///
/// NOTE: A password shorter than [minLength] (default 6) is never treated as
/// valid regardless of its strength level. Length validation is kept separate
/// so callers can show a distinct "too short" error while still showing the
/// strength level.
PasswordStrength evaluateStrength(String password) {
  if (password.isEmpty) return PasswordStrength.none;

  final hasLetter  = RegExp(r'[A-Za-z]').hasMatch(password);
  final hasDigit   = RegExp(r'[0-9]').hasMatch(password);
  final hasSpecial = RegExp(r'[@#$!%^&*()\-_=+\[\]{};:,.<>?/\\|`~]').hasMatch(password);

  if (hasLetter && hasDigit && hasSpecial) return PasswordStrength.strong;
  if (hasLetter && hasDigit)              return PasswordStrength.fair;
  return PasswordStrength.weak;
}

/// Returns true only when [password] is at least [minLength] characters long
/// AND its [PasswordStrength] is not [PasswordStrength.none].
bool isPasswordValid(String password, {int minLength = 6}) =>
    password.length >= minLength && evaluateStrength(password) != PasswordStrength.none;

// ─── Strength metadata helpers ────────────────────────────────────────────────

extension PasswordStrengthX on PasswordStrength {
  /// Human-readable label shown next to the bar.
  String get label {
    switch (this) {
      case PasswordStrength.none:   return '';
      case PasswordStrength.weak:   return 'Weak';
      case PasswordStrength.fair:   return 'Fair';
      case PasswordStrength.strong: return 'Strong';
    }
  }

  /// Number of filled segments (out of 3).
  int get filledSegments {
    switch (this) {
      case PasswordStrength.none:   return 0;
      case PasswordStrength.weak:   return 1;
      case PasswordStrength.fair:   return 2;
      case PasswordStrength.strong: return 3;
    }
  }

  /// Color used for the filled bar segments and label.
  Color get color {
    switch (this) {
      case PasswordStrength.none:   return Colors.transparent;
      case PasswordStrength.weak:   return const Color(0xFFE53935); // red
      case PasswordStrength.fair:   return const Color(0xFFF57C00); // orange
      case PasswordStrength.strong: return const Color(0xFF2E7D52); // green
    }
  }
}

// ─── Widget ───────────────────────────────────────────────────────────────────

/// A 3-segment strength bar with an animated colour transition and a label.
///
/// Usage:
/// ```dart
/// PasswordStrengthIndicator(password: _passwordController.text)
/// ```
class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  /// Minimum number of characters required. Shown as a hint when the password
  /// is non-empty but still too short.
  final int minLength;

  const PasswordStrengthIndicator({
    super.key,
    required this.password,
    this.minLength = 6,
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final strength = evaluateStrength(password);
    final isTooShort = password.length < minLength;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Segmented bar ───────────────────────────────────
        Row(
          children: [
            ...List.generate(3, (i) {
              final filled = !isTooShort && i < strength.filledSegments;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  margin: EdgeInsets.only(right: i < 2 ? 5 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: filled
                        ? strength.color
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
              );
            }),
            const SizedBox(width: 10),
            // Label
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                isTooShort ? 'Too short' : strength.label,
                key: ValueKey(isTooShort ? 'short' : strength.label),
                style: TextStyle(
                  color: isTooShort
                      ? const Color(0xFFE53935)
                      : strength.color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        // ── Hint row ────────────────────────────────────────
        const SizedBox(height: 8),
        _HintRow(
          met: password.length >= minLength,
          text: 'At least $minLength characters',
        ),
        const SizedBox(height: 4),
        _HintRow(
          met: RegExp(r'[0-9]').hasMatch(password),
          text: 'Contains a number',
        ),
        const SizedBox(height: 4),
        _HintRow(
          met: RegExp(r'[@#$!%^&*()\-_=+\[\]{};:,.<>?/\\|`~]').hasMatch(password),
          text: 'Contains a special character',
        ),
      ],
    );
  }
}

/// Single requirement hint line with a tick / cross icon.
class _HintRow extends StatelessWidget {
  final bool met;
  final String text;
  const _HintRow({required this.met, required this.text});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2E7D52);
    final unmet = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35);

    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            key: ValueKey(met),
            size: 13,
            color: met ? green : unmet,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: met ? green : unmet,
            fontSize: 11,
            fontWeight: met ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
