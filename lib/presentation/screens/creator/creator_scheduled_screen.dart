import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Scheduled Posts — manage content scheduled for future publishing.
///
/// Lists scheduled chirps and reels with their publish time, status, and
/// options to edit, reschedule, or delete.
class CreatorScheduledScreen extends StatefulWidget {
  const CreatorScheduledScreen({super.key});

  @override
  State<CreatorScheduledScreen> createState() => _CreatorScheduledScreenState();
}

class _CreatorScheduledScreenState extends State<CreatorScheduledScreen> {
  String _filter = 'All'; // All, Scheduled, Published, Failed

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestMode.isGuestMode;

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text(
          'Scheduled Posts',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: SparrowColors.primary),
            onPressed: () => _showScheduleDialog(),
          ),
        ],
      ),
      floatingActionButton: isGuest
          ? null
          : FloatingActionButton.extended(
              onPressed: _showScheduleDialog,
              backgroundColor: SparrowColors.primary,
              icon: const Icon(Icons.schedule, color: SparrowColors.textOnPrimary),
              label: const Text(
                'Schedule',
                style: TextStyle(
                  color: SparrowColors.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
      body: isGuest
          ? _buildGuestState()
          : RefreshIndicator(
              onRefresh: () async {},
              color: SparrowColors.primary,
              backgroundColor: SparrowColors.surface,
              child: Column(
                children: [
                  // Filter chips
                  _buildFilterChips(),
                  // Scheduled items list
                  Expanded(
                    child: _scheduledItems.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _scheduledItems.length,
                            itemBuilder: (context, index) =>
                                _ScheduledItem(item: _scheduledItems[index]),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  final List<Map<String, dynamic>> _scheduledItems = const [
    {
      'id': '1',
      'title': 'Morning Motivation Chirp',
      'preview': 'Start your week with positive energy...',
      'scheduledAt': '2026-11-25T09:00:00Z',
      'type': 'chirp',
      'status': 'scheduled',
      'mediaCount': 1,
    },
    {
      'id': '2',
      'title': 'Weekend Reel',
      'preview': 'Behind the scenes of our latest shoot',
      'scheduledAt': '2026-11-28T14:30:00Z',
      'type': 'reel',
      'status': 'scheduled',
      'mediaCount': 1,
    },
    {
      'id': '3',
      'title': 'Product Launch Announcement',
      'preview': 'Something big is coming this Friday',
      'scheduledAt': '2026-12-01T10:00:00Z',
      'type': 'chirp',
      'status': 'scheduled',
      'mediaCount': 3,
    },
  ];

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
              Icons.schedule,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Scheduling requires an account',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to schedule chirps and reels for future publishing.',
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

  Widget _buildFilterChips() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            'Filter',
            style: TextStyle(
              color: SparrowColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _FilterChip(label: 'All', isSelected: true),
                _FilterChip(label: 'Scheduled', isSelected: false),
                _FilterChip(label: 'Published', isSelected: false),
                _FilterChip(label: 'Failed', isSelected: false),
              ],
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
              Icons.schedule,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No scheduled posts',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Schedule chirps and reels to publish automatically.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SparrowColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showScheduleDialog,
            icon: const Icon(Icons.add, color: SparrowColors.textOnPrimary),
            label: const Text(
              'Schedule Post',
              style: TextStyle(
                color: SparrowColors.textOnPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: SparrowColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showScheduleDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController contentController = TextEditingController();
    DateTime? _selectedDateTime;
    String _selectedType = 'chirp';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SparrowColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusXLarge),
        ),
        title: const Text(
          'Schedule Post',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _TypeChip(
                      label: 'Chirp',
                      isSelected: _selectedType == 'chirp',
                      onSelected: (v) => setState(() => _selectedType = 'chirp'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TypeChip(
                      label: 'Reel',
                      isSelected: _selectedType == 'reel',
                      onSelected: (v) => setState(() => _selectedType = 'reel'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                style: const TextStyle(color: SparrowColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Title',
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
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                maxLines: 3,
                style: const TextStyle(color: SparrowColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Content',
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
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    final timePicked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (timePicked != null) {
                      _selectedDateTime = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        timePicked.hour,
                        timePicked.minute,
                      );
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SparrowColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
                    border: Border.all(color: SparrowColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: SparrowColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedDateTime != null
                              ? DateFormat('MMM d, yyyy • h:mm a').format(_selectedDateTime!)
                              : 'Select publish date & time',
                          style: TextStyle(
                            color: _selectedDateTime != null
                                ? SparrowColors.textPrimary
                                : SparrowColors.textTertiary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: SparrowColors.textTertiary,
                        size: 18,
                      ),
                    ],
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
            onPressed: () {
              if (titleController.text.isEmpty ||
                  contentController.text.isEmpty ||
                  _selectedDateTime == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill in all fields and select a date'),
                    backgroundColor: SparrowColors.error,
                  ),
                );
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${titleController.text} scheduled for $_selectedDateTime'),
                  backgroundColor: SparrowColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: SparrowColors.primary),
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}

/// Scheduled item row.
class _ScheduledItem extends StatelessWidget {
  final Map<String, dynamic> item;

  const _ScheduledItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final type = item['type'] as String? ?? 'chirp';
    final status = item['status'] as String? ?? 'scheduled';
    final scheduledAt = item['scheduledAt'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: SparrowColors.surface,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        border: Border.all(color: SparrowColors.border, width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: type == 'reel' ? SparrowColors.error.withValues(alpha: 0.15) : SparrowColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
          ),
          child: Icon(
            type == 'reel' ? Icons.videocam : Icons.text_fields,
            color: type == 'reel' ? SparrowColors.error : SparrowColors.primary,
            size: 24,
          ),
        ),
        title: Text(
          item['title'] as String? ?? 'Untitled',
          style: const TextStyle(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              item['preview'] as String? ?? '',
              style: TextStyle(
                color: SparrowColors.textSecondary,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(status),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: SparrowColors.textTertiary,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDate(scheduledAt),
                  style: TextStyle(
                    color: SparrowColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: SparrowColors.textSecondary, size: 20),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: SparrowColors.error, size: 20),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'scheduled':
        return SparrowColors.primary;
      case 'published':
        return SparrowColors.success;
      case 'failed':
        return SparrowColors.error;
      default:
        return SparrowColors.textSecondary;
    }
  }

  String _formatDate(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString);
      return DateFormat('MMM d, yyyy • h:mm a').format(dateTime.toLocal());
    } catch (_) {
      return isoString;
    }
  }
}

/// Filter chip.
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _FilterChip({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? SparrowColors.textOnPrimary : SparrowColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        selected: isSelected,
        onSelected: (_) {},
        backgroundColor: SparrowColors.surfaceVariant,
        selectedColor: SparrowColors.primary,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? SparrowColors.primary : SparrowColors.border,
            width: 1,
          ),
        ),
      ),
    );
  }
}

/// Content type chip for scheduling dialog.
class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? SparrowColors.textOnPrimary : SparrowColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: onSelected,
      backgroundColor: SparrowColors.surfaceVariant,
      selectedColor: SparrowColors.primary,
      showCheckmark: false,
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? SparrowColors.primary : SparrowColors.border,
          width: 1,
        ),
      ),
    );
  }
}
