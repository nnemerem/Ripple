import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/services/supabase_service.dart';

/// Screen showing who viewed a story (story owner only).
class StoryViewersScreen extends StatefulWidget {
  final String storyId;

  const StoryViewersScreen({super.key, required this.storyId});

  @override
  State<StoryViewersScreen> createState() => _StoryViewersScreenState();
}

class _StoryViewersScreenState extends State<StoryViewersScreen> {
  List<Map<String, dynamic>> _viewers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadViewers();
  }

  Future<void> _loadViewers() async {
    try {
      final viewers = await SupabaseService().getStoryViews(widget.storyId);
      if (mounted) {
        setState(() {
          _viewers = viewers;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text(
          'Viewers',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: SparrowColors.primary,
              ),
            )
          : _viewers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/visibility_off.svg',
                        width: 64,
                        height: 64,
                        colorFilter: ColorFilter.mode(
                          SparrowColors.textTertiary,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No viewers yet',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: SparrowColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _viewers.length,
                  itemBuilder: (context, index) {
                    final viewer = _viewers[index];
                    final profile =
                        viewer['viewer'] as Map<String, dynamic>?;
                    final viewedAt = viewer['viewed_at'] as String?;
                    return _ViewerTile(
                      username: profile?['username'] ?? 'Unknown',
                      displayName: profile?['display_name'],
                      avatarUrl: profile?['avatar_url'],
                      viewedAt: viewedAt,
                    );
                  },
                ),
    );
  }
}

/// A single viewer row.
class _ViewerTile extends StatelessWidget {
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final String? viewedAt;

  const _ViewerTile({
    required this.username,
    this.displayName,
    this.avatarUrl,
    this.viewedAt,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: SparrowColors.surfaceVariant,
          backgroundImage:
              avatarUrl != null && avatarUrl!.isNotEmpty
                  ? CachedNetworkImageProvider(avatarUrl!)
                  : null,
          child:
              (avatarUrl == null || avatarUrl!.isEmpty)
                  ? SvgPicture.asset(
                      'assets/icons/profile.svg',
                      width: 18,
                      height: 18,
                      colorFilter: ColorFilter.mode(
                        SparrowColors.textTertiary,
                        BlendMode.srcIn,
                      ),
                    )
                  : null,
        ),
        title: Text(
          username,
          style: const TextStyle(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        subtitle: displayName != null && displayName!.isNotEmpty
            ? Text(
                displayName!,
                style: TextStyle(
                  color: SparrowColors.textSecondary,
                  fontSize: 12,
                ),
              )
            : null,
        trailing: viewedAt != null
            ? Text(
                _formatViewedAt(viewedAt!),
                style: TextStyle(
                  color: SparrowColors.textTertiary,
                  fontSize: 11,
                ),
              )
            : null,
      ),
    );
  }

  String _formatViewedAt(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      return timeago.format(dateTime, locale: 'en_short');
    } catch (e) {
      return '';
    }
  }
}
