import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/services/supabase_service.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Moderation queue screen (staff only).
///
/// Lists pending reports and unresolved content flags. Moderators can review
/// reports and take enforcement action (warn, remove content, suspend,
/// terminate).
class ModerationQueueScreen extends StatefulWidget {
  const ModerationQueueScreen({super.key});

  @override
  State<ModerationQueueScreen> createState() => _ModerationQueueScreenState();
}

class _ModerationQueueScreenState extends State<ModerationQueueScreen> {
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _flags = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    try {
      final reports = await SupabaseService().getReports(status: 'pending', limit: 50);
      final flags = await SupabaseService().getUnresolvedFlags(limit: 50);
      if (mounted) {
        setState(() {
          _reports = reports;
          _flags = flags;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reviewReport({
    required String reportId,
    required String status,
    required String actionTaken,
    String? notes,
  }) async {
    try {
      await SupabaseService().reviewReport(
        reportId: reportId,
        status: status,
        actionTaken: actionTaken,
        moderatorNotes: notes,
      );
      _loadQueue();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report reviewed'),
            backgroundColor: SparrowColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to review report: $e'),
            backgroundColor: SparrowColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _resolveFlag(String flagId) async {
    try {
      await SupabaseService().resolveFlag(flagId);
      _loadQueue();
    } catch (_) {}
  }

  void _showReviewDialog(Map<String, dynamic> report) {
    final reportId = report['id'] as String;
    final reporter = report['reporter'] as Map<String, dynamic>?;
    final targetType = report['target_type'] as String? ?? 'content';
    final targetId = report['target_id'] as String? ?? '';
    final reason = report['reason'] as String? ?? '';
    final description = report['description'] as String?;

    String _selectedStatus = 'resolved';
    String _selectedAction = 'none';
    final TextEditingController _notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SparrowColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusXLarge),
        ),
        title: Text(
          'Review Report',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Reported $targetType',
                style: const TextStyle(
                  color: SparrowColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              Text(
                targetId.length > 20 ? '${targetId.substring(0, 20)}...' : targetId,
                style: const TextStyle(
                  color: SparrowColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Reason: ${_reasonLabel(reason)}',
                style: const TextStyle(
                  color: SparrowColors.textPrimary,
                  fontSize: 13,
                ),
              ),
              if (description != null && description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Description: $description',
                  style: const TextStyle(
                    color: SparrowColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Action taken',
                style: TextStyle(color: SparrowColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ...const [
                ('none', 'No action'),
                ('warn', 'Warn user'),
                ('remove_content', 'Remove content'),
                ('suspend_account', 'Suspend account'),
                ('terminate_account', 'Terminate account'),
              ].map((action) => RadioListTile<String>(
                title: Text(action.$2, style: const TextStyle(fontSize: 13)),
                value: action.$1,
                groupValue: _selectedAction,
                onChanged: (v) => setState(() => _selectedAction = v ?? 'none'),
                activeColor: SparrowColors.primary,
                contentPadding: EdgeInsets.zero,
                dense: true,
              )),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                maxLines: 3,
                style: const TextStyle(color: SparrowColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Moderator notes (optional)...',
                  hintStyle: TextStyle(color: SparrowColors.textTertiary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
                    borderSide: BorderSide(color: SparrowColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
                    borderSide: BorderSide(color: SparrowColors.primary),
                  ),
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
            onPressed: () => _reviewReport(
              reportId: reportId,
              status: _selectedStatus,
              actionTaken: _selectedAction,
              notes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            ),
            style: ElevatedButton.styleFrom(backgroundColor: SparrowColors.primary),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  String _reasonLabel(String reason) {
    switch (reason) {
      case 'spam':
        return 'Spam';
      case 'harassment':
        return 'Harassment or bullying';
      case 'hate_speech':
        return 'Hate speech';
      case 'violence':
        return 'Violence or physical harm';
      case 'nudity':
        return 'Nudity or sexual content';
      case 'copyright':
        return 'Copyright infringement';
      case 'self_harm':
        return 'Self-harm';
      case 'misinformation':
        return 'Misinformation';
      case 'impersonation':
        return 'Impersonation';
      case 'other':
        return 'Other';
      default:
        return reason;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestMode.isGuestMode;

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text('Moderation Queue', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: isGuest
          ? _buildGuestState()
          : _isLoading
              ? const Center(child: CircularProgressIndicator(color: SparrowColors.primary))
              : RefreshIndicator(
                  onRefresh: _loadQueue,
                  color: SparrowColors.primary,
                  backgroundColor: SparrowColors.surface,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Reports section
                      _buildSectionHeader('Pending Reports (${_reports.length})'),
                      if (_reports.isEmpty)
                        _buildEmptySection('No pending reports.')
                      else
                        ..._reports.map((report) => _ReportTile(
                          report: report,
                          onReview: () => _showReviewDialog(report),
                        )),
                      const SizedBox(height: 32),
                      // Flags section
                      _buildSectionHeader('Content Flags (${_flags.length})'),
                      if (_flags.isEmpty)
                        _buildEmptySection('No unresolved flags.')
                      else
                        ..._flags.map((flag) => _FlagTile(
                          flag: flag,
                          onResolve: () => _resolveFlag(flag['id'] as String),
                        )),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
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
              Icons.security,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Moderator access required',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in with a moderator account to review reports.',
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: SparrowColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptySection(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: SparrowColors.textTertiary, fontSize: 13),
        ),
      ),
    );
  }
}

/// A single report row in the moderation queue.
class _ReportTile extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onReview;

  const _ReportTile({
    required this.report,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final reporter = report['reporter'] as Map<String, dynamic>?;
    final reason = report['reason'] as String? ?? '';
    final createdAt = report['created_at'] as String?;

    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: SparrowColors.surfaceVariant,
          backgroundImage: reporter?['avatar_url'] != null
              ? CachedNetworkImageProvider(reporter!['avatar_url'])
              : null,
          child: reporter?['avatar_url'] == null
              ? Text(
                  reporter?['username']?[0]?.toUpperCase() ?? '?',
                  style: const TextStyle(
                    color: SparrowColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                )
              : null,
        ),
        title: Text(
          reporter?['username'] ?? 'Unknown',
          style: const TextStyle(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reported ${report['target_type'] as String? ?? 'content'} — ${_reasonLabel(reason)}',
              style: TextStyle(
                color: SparrowColors.textSecondary,
                fontSize: 12,
              ),
            ),
            if (createdAt != null)
              Text(
                _formatDate(createdAt),
                style: TextStyle(
                  color: SparrowColors.textTertiary,
                  fontSize: 11,
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.gavel, color: SparrowColors.primary, size: 22),
          onPressed: onReview,
        ),
      ),
    );
  }

  String _reasonLabel(String reason) {
    switch (reason) {
      case 'spam':
        return 'Spam';
      case 'harassment':
        return 'Harassment';
      case 'hate_speech':
        return 'Hate speech';
      case 'violence':
        return 'Violence';
      case 'nudity':
        return 'Nudity';
      case 'copyright':
        return 'Copyright';
      case 'self_harm':
        return 'Self-harm';
      case 'misinformation':
        return 'Misinformation';
      case 'impersonation':
        return 'Impersonation';
      case 'other':
        return 'Other';
      default:
        return reason;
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

/// A single content flag row in the moderation queue.
class _FlagTile extends StatelessWidget {
  final Map<String, dynamic> flag;
  final VoidCallback onResolve;

  const _FlagTile({
    required this.flag,
    required this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    final flagType = flag['flag_type'] as String? ?? 'spam';
    final targetType = flag['target_type'] as String? ?? 'content';
    final createdAt = flag['created_at'] as String?;

    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: SparrowColors.error.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.warning, color: SparrowColors.error, size: 20),
        ),
        title: Text(
          'Flagged $targetType',
          style: const TextStyle(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Flag type: ${_flagTypeLabel(flagType)}',
              style: TextStyle(
                color: SparrowColors.textSecondary,
                fontSize: 12,
              ),
            ),
            if (createdAt != null)
              Text(
                _formatDate(createdAt),
                style: TextStyle(
                  color: SparrowColors.textTertiary,
                  fontSize: 11,
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.check, color: SparrowColors.success, size: 22),
          onPressed: onResolve,
        ),
      ),
    );
  }

  String _flagTypeLabel(String type) {
    switch (type) {
      case 'spam':
        return 'Spam';
      case 'duplicate':
        return 'Duplicate content';
      case 'rapid_posting':
        return 'Rapid posting';
      case 'suspicious':
        return 'Suspicious activity';
      default:
        return type;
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
