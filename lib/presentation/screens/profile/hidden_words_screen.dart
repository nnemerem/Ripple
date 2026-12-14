import 'package:flutter/material.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/services/supabase_service.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Screen listing the current user's hidden words, with add/remove actions.
/// Guest-mode guarded.
class HiddenWordsScreen extends StatefulWidget {
  const HiddenWordsScreen({super.key});

  @override
  State<HiddenWordsScreen> createState() => _HiddenWordsScreenState();
}

class _HiddenWordsScreenState extends State<HiddenWordsScreen> {
  List<String> _words = [];
  bool _isLoading = true;
  final Set<String> _removing = {};
  final _newWordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  @override
  void dispose() {
    _newWordController.dispose();
    super.dispose();
  }

  Future<void> _loadWords() async {
    if (GuestMode.isGuestMode) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final words = await SupabaseService().getHiddenWords();
      if (mounted) {
        setState(() {
          _words = words;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addWord() async {
    final word = _newWordController.text.trim();
    if (word.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await SupabaseService().addHiddenWord(word);
      _newWordController.clear();
      await _loadWords();
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to add hidden word'),
            backgroundColor: SparrowColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _removeWord(String word) async {
    setState(() => _removing.add(word));
    try {
      await SupabaseService().removeHiddenWord(word);
      if (mounted) {
        setState(() {
          _words.remove(word);
          _removing.remove(word);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed "$word" from hidden words'),
            backgroundColor: SparrowColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _removing.remove(word));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to remove hidden word'),
            backgroundColor: SparrowColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text('Hidden Words', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: SparrowColors.primary))
          : Column(
              children: [
                // Add word input
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SparrowColors.surface,
                    border: Border(
                      bottom: BorderSide(color: SparrowColors.divider, width: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _newWordController,
                          style: const TextStyle(
                            color: SparrowColors.textPrimary,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Add a word or phrase to hide',
                            hintStyle: TextStyle(
                              color: SparrowColors.textTertiary,
                              fontSize: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SparrowConstants.borderRadiusMedium,
                              ),
                              borderSide: const BorderSide(
                                color: SparrowColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                SparrowConstants.borderRadiusMedium,
                              ),
                              borderSide: const BorderSide(
                                color: SparrowColors.primary,
                                width: 1.5,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: (_) => _addWord(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Semantics(
                          label: 'Add hidden word',
                          button: true,
                          child: IconButton(
                            onPressed: _isLoading ? null : _addWord,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation(
                                            SparrowColors.textSecondary,
                                          ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.add,
                                    color: SparrowColors.primary,
                                    size: 20,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Words list
                Expanded(
                  child: _words.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _words.length,
                          itemBuilder: (context, index) {
                            final word = _words[index];
                            final isRemoving = _removing.contains(word);
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _removeWord(word),
                                borderRadius: BorderRadius.circular(
                                  SparrowConstants.borderRadiusMedium,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: SparrowColors.divider,
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          word,
                                          style: const TextStyle(
                                            color: SparrowColors.textPrimary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      if (isRemoving)
                                        const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation(
                                              SparrowColors.textSecondary,
                                            ),
                                          ),
                                        )
                                      else
                                        Icon(
                                          Icons.close,
                                          color: SparrowColors.textTertiary,
                                          size: 18,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: SparrowColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hide_source,
              color: SparrowColors.textSecondary,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No hidden words',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: SparrowColors.textPrimary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hidden words will be filtered from comments and message requests.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: SparrowColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
