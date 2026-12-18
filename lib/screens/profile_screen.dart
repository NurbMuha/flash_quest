import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/achievement.dart';
import '../providers/library_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/theme_provider.dart';
import '../services/secure_storage_service.dart';
import '../widgets/achievement_badge.dart';
import '../widgets/level_card.dart';
import '../widgets/stat_tile.dart';

/// Player profile: nickname, stats, achievements and settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _secureStorage = const SecureStorageService();
  String _nickname = 'Learner';

  @override
  void initState() {
    super.initState();
    _loadNickname();
  }

  Future<void> _loadNickname() async {
    try {
      final saved = await _secureStorage.loadNickname();
      if (saved != null && mounted) {
        setState(() => _nickname = saved);
      }
    } catch (_) {
      // Keychain not available (e.g. in tests): keep the default name.
    }
  }

  Future<void> _editNickname() async {
    // The dialog owns its controller, so it is disposed only after the
    // closing animation ends (disposing it here crashed mid-animation).
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _NicknameDialog(initialName: _nickname),
    );

    final trimmed = newName?.trim() ?? '';
    if (trimmed.isEmpty) return;

    await _secureStorage.saveNickname(trimmed);
    if (mounted) setState(() => _nickname = trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final deckCount = context.watch<LibraryProvider>().decks.length;
    final isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ---- Nickname ----
        Row(
          children: [
            CircleAvatar(
              radius: 32,
              child: Text(
                _nickname[0].toUpperCase(),
                style: textTheme.headlineMedium,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _nickname,
                style: textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              onPressed: _editNickname,
              tooltip: 'Edit nickname',
              icon: const Icon(Icons.edit),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const LevelCard(),
        const SizedBox(height: 12),

        // ---- Stats ----
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.bolt,
                value: '${progress.xp}',
                label: 'Total XP',
                color: Colors.amber,
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.repeat,
                value: '${progress.totalReviews}',
                label: 'Reviews',
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.local_fire_department,
                value: '${progress.bestStreak}',
                label: 'Best streak',
                color: Colors.deepOrange,
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.style,
                value: '$deckCount',
                label: 'Decks',
                color: Colors.teal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ---- Achievements ----
        Text('Achievements', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        GridView.builder(
          // The outer ListView scrolls, so this grid must not scroll itself.
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: allAchievements.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            // Responsive: more columns on wider screens automatically.
            maxCrossAxisExtent: 120,
            // Fixed tile height: tall enough for the icon + 2 lines of text.
            mainAxisExtent: 136,
          ),
          itemBuilder: (context, index) {
            final achievement = allAchievements[index];
            return AchievementBadge(
              achievement: achievement,
              isUnlocked: progress.isUnlocked(achievement),
            );
          },
        ),
        const SizedBox(height: 24),

        // ---- Settings ----
        Text('Settings', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Saved on your device'),
            secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
            value: isDarkMode,
            // context.read: inside a callback we only call a method.
            onChanged: (_) => context.read<ThemeProvider>().toggleTheme(),
          ),
        ),
      ],
    );
  }
}

/// Dialog for editing the nickname. Pops with the entered text, or null.
class _NicknameDialog extends StatefulWidget {
  const _NicknameDialog({required this.initialName});

  final String initialName;

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your nickname'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 20,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
