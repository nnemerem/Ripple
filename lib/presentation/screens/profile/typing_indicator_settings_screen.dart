import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/core/services/app_preferences_service.dart';

class TypingIndicatorSettingsScreen extends StatefulWidget {
  const TypingIndicatorSettingsScreen({super.key});

  @override
  State<TypingIndicatorSettingsScreen> createState() =>
      _TypingIndicatorSettingsScreenState();
}

class _TypingIndicatorSettingsScreenState
    extends State<TypingIndicatorSettingsScreen> {
  final _preferences = AppPreferencesService();
  late final TextEditingController _textController;
  late String _emoji;
  late String _animation;

  static const _ideas = [
    'is typing...',
    'is crafting a reply...',
    'is finding the right words...',
    'is sending good vibes...',
    'is thinking...',
  ];

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: _preferences.typingIndicatorText,
    );
    _emoji = _preferences.typingIndicatorEmoji;
    _animation = _preferences.typingIndicatorAnimation;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _saveText(String value) async {
    final text = value.trim().isEmpty ? 'is typing...' : value.trim();
    if (text.length > 40) return;
    await _preferences.setTypingIndicatorText(text);
    if (mounted) setState(() {});
  }

  Future<void> _setEmoji(String emoji) async {
    setState(() => _emoji = emoji);
    await _preferences.setTypingIndicatorEmoji(emoji);
  }

  Future<void> _setAnimation(String animation) async {
    setState(() => _animation = animation);
    await _preferences.setTypingIndicatorAnimation(animation);
  }

  Future<void> _surpriseMe() async {
    final random = Random();
    final text = _ideas[random.nextInt(_ideas.length)];
    final emoji = const ['✨', '💬', '👀', '🫶'][random.nextInt(4)];
    final animation = const ['dots', 'pulse', 'none'][random.nextInt(3)];
    _textController.text = text;
    setState(() {
      _emoji = emoji;
      _animation = animation;
    });
    await Future.wait([
      _preferences.setTypingIndicatorText(text),
      _preferences.setTypingIndicatorEmoji(emoji),
      _preferences.setTypingIndicatorAnimation(animation),
    ]);
  }

  Future<void> _reset() async {
    _textController.text = 'is typing...';
    setState(() {
      _emoji = '';
      _animation = 'dots';
    });
    await Future.wait([
      _preferences.setTypingIndicatorText('is typing...'),
      _preferences.setTypingIndicatorEmoji(''),
      _preferences.setTypingIndicatorAnimation('dots'),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final preview = _textController.text.trim().isEmpty
        ? 'N.O ${_preferences.typingIndicatorText}'
        : 'N.O ${_textController.text.trim()}';
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(title: const Text('Typing Indicator')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Container(
            height: 220,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: SparrowColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: SparrowColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_animation != 'none') ...[
                  Icon(Icons.more_horiz, color: SparrowColors.primary, size: 28),
                  const SizedBox(width: 10),
                ],
                if (_emoji.isNotEmpty) ...[
                  Text(_emoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    preview,
                    style: TextStyle(
                      color: SparrowColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Emojis', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              _EmojiOption(emoji: '✨', selected: _emoji == '✨', onTap: () => _setEmoji(_emoji == '✨' ? '' : '✨')),
              const SizedBox(width: 10),
              _EmojiOption(emoji: '💬', selected: _emoji == '💬', onTap: () => _setEmoji(_emoji == '💬' ? '' : '💬')),
              const SizedBox(width: 10),
              _EmojiOption(emoji: '👀', selected: _emoji == '👀', onTap: () => _setEmoji(_emoji == '👀' ? '' : '👀')),
            ],
          ),
          const SizedBox(height: 24),
          Text('Animation', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'dots', label: Text('Dots')),
              ButtonSegment(value: 'pulse', label: Text('Pulse')),
              ButtonSegment(value: 'none', label: Text('None')),
            ],
            selected: {_animation},
            onSelectionChanged: (values) => _setAnimation(values.first),
          ),
          const SizedBox(height: 24),
          Text('Styling', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          TextField(
            controller: _textController,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Text others see',
              hintText: 'is typing...',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {});
              _saveText(value);
            },
          ),
          const SizedBox(height: 8),
          Text(
            "When you're typing, people in the conversation will see this instead of the default typing indicator.",
            style: TextStyle(color: SparrowColors.textTertiary, height: 1.4),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _surpriseMe,
            icon: const Icon(Icons.casino_outlined),
            label: const Text('Surprise Me'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({required this.emoji, required this.selected, required this.onTap});

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            color: selected ? SparrowColors.primary.withValues(alpha: 0.15) : SparrowColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? SparrowColors.primary : SparrowColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 30)),
        ),
      ),
    );
  }
}
