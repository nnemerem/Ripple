import 'package:flutter/material.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/services/supabase_service.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Appeals screen — file an appeal and view your appeal history.
class AppealsScreen extends StatefulWidget {
  const AppealsScreen({super.key});

  @override
  State<AppealsScreen> createState() => _AppealsScreenState();
}

class _AppealsScreenState extends State<AppealsScreen> {
  List<Map<String, dynamic>> _appeals = [];
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadAppeals();
  }

  Future<void> _loadAppeals() async {
    if (GuestMode.isGuestMode) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final appeals = await SupabaseService().getMyAppeals();
      if (mounted) {
        setState(() {
          _appeals = appeals;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFileAppealDialog() {
    final explanationController = TextEditingController();
    String? _selectedType;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SparrowColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusXLarge),
        ),
        title: const Text(
          'File an Appeal',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'What are you appealing?',
                style: TextStyle(color: SparrowColors.textPrimary, fontSize: 14),
              ),
              const SizedBox(height: 12),
              ...const [
                ('content_removal', 'Content removal'),
                ('account_suspension', 'Account suspension'),
                ('account_termination', 'Account termination'),
              ].map((type) => _AppealTypeTile(
                type: type.$1,
                label: type.$2,
                isSelected: _selectedType == type.$1,
                onTap: () => setState(() => _selectedType = type.$1),
              )),
              const SizedBox(height: 16),
              TextField(
                controller: explanationController,
                maxLines: 4,
                maxLength: 1000,
                style: const TextStyle(color: SparrowColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Explain why you believe the action was incorrect...',
                  hintStyle: TextStyle(color: SparrowColors.textTertiary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
                    borderSide: BorderSide(color: SparrowColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
                    borderSide: BorderSide(color: SparrowColors.primary),
                  ),
                  counterStyle: TextStyle(color: SparrowColors.textTertiary, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _selectedType == null || explanationController.text.trim().isEmpty
                ? null
                : () async {
                    Navigator.pop(context);
                    try {
                      await SupabaseService().createAppeal(
                        appealType: _selectedType!,
                        explanation: explanationController.text.trim(),
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Appeal submitted. Our team will review it.'),
                            backgroundColor: SparrowColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        _loadAppeals();
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to submit appeal: $e'),
                            backgroundColor: SparrowColors.error,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(backgroundColor: SparrowColors.primary),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestMode.isGuestMode;

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text('Appeals', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: isGuest
          ? _buildGuestState()
          : _isLoading
              ? const Center(child: CircularProgressIndicator(color: SparrowColors.primary))
              : _appeals.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _loadAppeals,
                      color: SparrowColors.primary,
                      backgroundColor: SparrowColors.surface,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _appeals.length,
                        itemBuilder: (context, index) {
                          final appeal = _appeals[index];
                          return _AppealTile(
                            type: appeal['appeal_type'] as String? ?? 'content_removal',
                            status: appeal['status'] as String? ?? 'pending',
                            explanation: appeal['explanation'] as String?,
                            createdAt: appeal['created_at'] as String?,
                            reviewedAt: appeal['reviewed_at'] as String?,
                            moderatorNotes: appeal['moderator_notes'] as String?,
                          );
                        },
                      ),
                    ),
      ),
      floatingActionButton: isGuest
          ? null
          : FloatingActionButton.extended(
              onPressed: _showFileAppealDialog,
              icon: const Icon(Icons.flag),
              label: const Text('File Appeal'),
              backgroundColor: SparrowColors.primary,
            ),
    );
  }

  Widget _buildGuestState() {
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
              Icons.gavel,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Sign in to file appeals',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You need to sign in before you can file an appeal.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SparrowColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: SparrowColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: const Text(
              'Sign In',
              style: TextStyle(
                color: SparrowColors.textOnPrimary,
                fontWeight: FontWeight.w600,
              ),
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
              Icons.gavel,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No appeals yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'If content you posted was removed or your account was '
            'suspended, you can file an appeal here.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SparrowColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// A single appeal type selection tile.
class _AppealTypeTile extends StatelessWidget {
  final String type;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _AppealTypeTile({
    required this.type,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? SparrowColors.primary.withValues(alpha: 0.1)
                : SparrowColors.surfaceVariant,
            border: Border.all(
              color: isSelected ? SparrowColors.primary : SparrowColors.border,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? SparrowColors.primary : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? SparrowColors.primary : SparrowColors.textTertiary,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 12, color: SparrowColors.textOnPrimary)
                    : null,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: SparrowColors.textPrimary,
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single appeal row.
class _AppealTile extends StatelessWidget {
  final String type;
  final String status;
  final String? explanation;
  final String? createdAt;
  final String? reviewedAt;
  final String? moderatorNotes;

  const _AppealTile({
    required this.type,
    required this.status,
    this.explanation,
    this.createdAt,
    this.reviewedAt,
    this.moderatorNotes,
  });

  @override
  Widget build(BuildContext context) {
    final isResolved = status != 'pending' && status != 'reviewing';
    final statusColor = _statusColor(status);

    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          _typeLabel(type),
          style: const TextStyle(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (explanation != null && explanation!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  explanation!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: SparrowColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _statusLabel(status),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (createdAt != null) ...[
                  const SizedBox(width: 12),
                  Text(
                    _formatDate(createdAt!),
                    style: TextStyle(
                      color: SparrowColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
            if (isResolved && moderatorNotes != null && moderatorNotes!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Moderator: $moderatorNotes',
                  style: TextStyle(
                    color: SparrowColors.textTertiary,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
        trailing: isResolved
            ? const Icon(Icons.check_circle, color: SparrowColors.textTertiary)
            : const Icon(Icons.pending, color: SparrowColors.textTertiary),
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'content_removal':
        return 'Content removal appeal';
      case 'account_suspension':
        return 'Account suspension appeal';
      case 'account_termination':
        return 'Account termination appeal';
      default:
        return 'Appeal';
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'reviewing':
        return 'Under review';
      case 'granted':
        return 'Granted';
      case 'denied':
        return 'Denied';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
      case 'reviewing':
        return SparrowColors.warning;
      case 'granted':
        return SparrowColors.success;
      case 'denied':
        return SparrowColors.error;
      default:
        return SparrowColors.textTertiary;
    }
  }

  String _formatDate(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return '';
    }
  }
}
