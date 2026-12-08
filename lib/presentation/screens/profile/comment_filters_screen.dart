import 'package:flutter/material.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/services/supabase_service.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Screen to configure who can comment on the current user's posts and reels.
/// Guest-mode guarded.
class CommentFiltersScreen extends StatefulWidget {
  const CommentFiltersScreen({super.key});

  @override
  State<CommentFiltersScreen> createState() => _CommentFiltersScreenState();
}

class _CommentFiltersScreenState extends State<CommentFiltersScreen> {
  String _filter = 'everyone';
  bool _isLoading = true;
  bool _isSaving = false;

  static const Map<String, String> _filterLabels = {
    'everyone': 'Everyone',
    'people_you_follow': 'People you follow',
    'followers_only': 'Followers only',
  };

  static const Map<String, String> _filterDescriptions = {
    'everyone': 'Anyone can comment on your chirps and reels.',
    'people_you_follow': 'Only people you follow can comment.',
    'followers_only': 'Only your followers can comment.',
  };

  @override
  void initState() {
    super.initState();
    _loadFilter();
  }

  Future<void> _loadFilter() async {
    if (GuestMode.isGuestMode) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final filter = await SupabaseService().getCommentFilter();
      if (mounted) {
        setState(() {
          _filter = filter;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveFilter(String filterType) async {
    setState(() => _isSaving = true);
    try {
      await SupabaseService().setCommentFilter(filterType);
      if (mounted) {
        setState(() {
          _filter = filterType;
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Comment filter updated'),
            backgroundColor: SparrowColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to update comment filter'),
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
        title: const Text('Comment Filters', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: SparrowColors.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Who can comment on your chirps and reels?',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: SparrowColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 16),
                ..._filterLabels.entries.map((entry) {
                  final key = entry.key;
                  final label = entry.value;
                  final desc = _filterDescriptions[key] ?? '';
                  final isSelected = _filter == key;
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isSaving ? null : () => _saveFilter(key),
                      borderRadius: BorderRadius.circular(
                        SparrowConstants.borderRadiusLarge,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? SparrowColors.primary.withValues(alpha: 0.1)
                              : SparrowColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(
                            SparrowConstants.borderRadiusLarge,
                          ),
                          border: Border.all(
                            color: isSelected
                                ? SparrowColors.primary
                                : SparrowColors.border,
                            width: isSelected ? 1.5 : 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Semantics(
                                label: '$label, ${isSelected ? 'selected' : 'not selected'}',
                                button: true,
                                child: Radio<String>(
                                  value: key,
                                  groupValue: _filter,
                                  onChanged: _isSaving
                                      ? null
                                      : (value) => _saveFilter(value!),
                                  activeColor: SparrowColors.primary,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? SparrowColors.textPrimary
                                          : SparrowColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    desc,
                                    style: TextStyle(
                                      color: SparrowColors.textTertiary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check,
                                color: SparrowColors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 24),
                if (_isSaving)
                  const Center(
                    child: CircularProgressIndicator(
                      color: SparrowColors.primary,
                    ),
                  ),
              ],
            ),
    );
  }
}
