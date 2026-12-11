import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import '../theme/theme_notifier.dart';
import '../theme/user_session.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color _gold = Color(0xFFC9922A);
  static const Color _goldLight = Color(0xFFE8B84B);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final session = UserSession.of(context);

    // Reactive: rebuilds whenever the name changes.
    return ValueListenableBuilder<String>(
      valueListenable: session,
      builder: (context, _, 1) {
        final firstName = session.firstName;
        final displayName = firstName.isNotEmpty ? firstName : 'Reader';
        final avatarLetter = firstName.isNotEmpty
            ? firstName[0].toUpperCase()
            : 'R';

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Page header ───────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'My Profile',
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: cs.onSurface.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        tooltip: 'Edit profile',
                        onPressed: () => _showEditDialog(context, session),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: _gold,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Avatar + identity ─────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      // Gold-ring avatar with initial letter
                      Container(
                        width: 86,
                        height: 86,
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [_goldLight, _gold],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.surface,
                          ),
                          child: Center(
                            child: Text(
                              avatarLetter,
                              style: const TextStyle(
                                color: _gold,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        displayName,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Welcome to your QaNa library',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.5),
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _gold.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _gold.withValues(alpha: 0.25)),
                        ),
                        child: const Text(
                          '✦  QaNa Reader',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // ── Reading statistics ────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        child: _StatItem(value: '0', label: 'Completed'),
                      ),
                      _StatDivider(),
                      Expanded(
                        child: _StatItem(value: '0', label: 'Reading'),
                      ),
                      _StatDivider(),
                      Expanded(
                        child: _StatItem(value: '0', label: 'Favorites'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── PREFERENCES ───────────────────────────────────────
                const _SectionLabel('PREFERENCES'),
                const SizedBox(height: 12),

                // Appearance picker (Light / Dark / System)
                const _AppearanceTile(),

                _SettingsTile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  subtitle: 'Reading updates and alerts',
                  onTap: () => _comingSoon(context, 'Notifications'),
                ),

                _SettingsTile(
                  icon: Icons.language_rounded,
                  label: 'Language',
                  subtitle: 'App language preferences',
                  onTap: () => _comingSoon(context, 'Language'),
                ),

                const SizedBox(height: 22),

                // ── SUPPORT ───────────────────────────────────────────
                const _SectionLabel('SUPPORT'),
                const SizedBox(height: 12),

                _SettingsTile(
                  icon: Icons.shield_outlined,
                  label: 'Privacy & Security',
                  subtitle: 'Your privacy and account safety',
                  onTap: () => _comingSoon(context, 'Privacy & Security'),
                ),

                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  label: 'Help & Support',
                  subtitle: 'Get help with QaNa',
                  onTap: () => _comingSoon(context, 'Help & Support'),
                ),

                const SizedBox(height: 22),

                // ── ACCOUNT ───────────────────────────────────────────
                const _SectionLabel('ACCOUNT'),
                const SizedBox(height: 12),

                Material(
                  color: Colors.redAccent.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(13),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(13),
                    onTap: () => _confirmSignOut(context, session),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: Colors.redAccent.withValues(alpha: 0.18),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.logout_rounded,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          SizedBox(width: 13),
                          Expanded(
                            child: Text(
                              'Sign out',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                Center(
                  child: Text(
                    'ቃና  ·  AMHARIC STORIES, BOUNDLESS IMAGINATION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.35),
                      fontSize: 9,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Dialogs / helpers ──────────────────────────────────────────────────────

  void _showEditDialog(BuildContext context, UserSession session) {
    final controller = TextEditingController(text: session.fullName);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Full name',
            hintText: 'Enter your name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) session.setName(name);
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature will be added in a later step.')),
    );
  }

  void _confirmSignOut(BuildContext context, UserSession session) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Are you sure you want to leave QaNa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              session.clear(); // wipe persisted name
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                (route) => false,
              );
            },
            child: const Text(
              'Sign out',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Appearance tile ──────────────────────────────────────────────────────────
//
// Shows three clearly-labelled options in a compact segmented-style layout.
// The active option is highlighted with the gold accent; inactive options
// are muted.  Tapping an option switches the theme immediately and persists
// the choice through [ThemeNotifier].

class _AppearanceTile extends StatelessWidget {
  const _AppearanceTile();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final notifier = ThemeNotifier.of(context);

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: notifier,
      builder: (context, mode, _) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
          decoration: BoxDecoration(
            color: cs.onSurface.withValues(alpha: 0.045),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row: icon + label
              Row(
                children: [
                  const Icon(
                    Icons.palette_outlined,
                    color: Color(0xFFC9922A),
                    size: 20,
                  ),
                  const SizedBox(width: 11),
                  Text(
                    'Appearance',
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Three-option selector
              Row(
                children: [
                  _AppearanceOption(
                    icon: Icons.light_mode_rounded,
                    label: 'Light',
                    active: mode == ThemeMode.light,
                    onTap: () => _setMode(notifier, ThemeMode.light),
                  ),
                  const SizedBox(width: 8),
                  _AppearanceOption(
                    icon: Icons.dark_mode_rounded,
                    label: 'Dark',
                    active: mode == ThemeMode.dark,
                    onTap: () => _setMode(notifier, ThemeMode.dark),
                  ),
                  const SizedBox(width: 8),
                  _AppearanceOption(
                    icon: Icons.brightness_auto_rounded,
                    label: 'System',
                    active: mode == ThemeMode.system,
                    onTap: () => _setMode(notifier, ThemeMode.system),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _setMode(ThemeNotifier notifier, ThemeMode target) {
    if (notifier.value != target) notifier.setMode(target);
  }
}

/// A single tappable appearance option button.
class _AppearanceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AppearanceOption({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  static const _gold = Color(0xFFC9922A);
  static const _goldLight = Color(0xFFE8B84B);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: active
                ? const LinearGradient(
                    colors: [_goldLight, _gold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: active ? null : cs.onSurface.withValues(alpha: 0.06),
            border: Border.all(
              color: active
                  ? Colors.transparent
                  : cs.onSurface.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? Colors.black : cs.onSurface.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.black : cs.onSurface.withValues(alpha: 0.55),
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Reusable settings row ────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cs.onSurface.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFFC9922A), size: 21),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: cs.onSurface.withValues(alpha: 0.35),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Reading statistics ───────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFC9922A),
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 32, color: Theme.of(context).dividerColor);
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.3,
    ),
  );
}
