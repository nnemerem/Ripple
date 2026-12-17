import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sparrow/presentation/components/flutters_list_sheet.dart';
import 'package:sparrow/presentation/components/double_tap_flutter_burst.dart';
import 'package:sparrow/presentation/components/animated_action_button.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:video_player/video_player.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/core/utils/relation_count.dart';

typedef FlutterCallback = void Function(String chirpId, bool currentlyFluttered);
typedef SaveCallback = void Function(String chirpId);
typedef ShareCallback = void Function(String chirpId);
typedef HideCallback = void Function(String chirpId);
typedef TapCallback = void Function();

class ChirpCard extends StatelessWidget {
  final Map<String, dynamic> chirp;
  final bool isSaved;
  final FlutterCallback onFlutter;
  final SaveCallback onSave;
  final ShareCallback onShare;
  final HideCallback onHide;
  final TapCallback onTap;

  const ChirpCard({
    super.key,
    required this.chirp,
    this.isSaved = false,
    required this.onFlutter,
    required this.onSave,
    required this.onShare,
    required this.onHide,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final profile = chirp['profiles'] as Map<String, dynamic>?;
    final mediaUrls = _getMediaUrls();
    final isCarousel = mediaUrls.length > 1;
    final fluttersCount = _getFluttersCount();
    final commentsCount = _getCommentsCount();
    final isLiked = _getIsLiked();
    final caption = chirp['caption'] as String?;
    final location = chirp['location'] as String?;
    final createdAt = chirp['created_at'] as String?;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: SparrowColors.background,
        border: Border(
          bottom: BorderSide(color: SparrowColors.divider, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(context, profile, location, createdAt),

          // Media (image/video/carousel)
          _buildMedia(context, mediaUrls, isCarousel),

          // Actions
          _buildActions(context, fluttersCount, commentsCount, isLiked),

          // Flutters count
          if (fluttersCount > 0) _buildFluttersCount(context, fluttersCount),

          // Caption
          if (caption != null && caption.isNotEmpty) _buildCaption(context, profile, caption),

          // Comments preview
          if (commentsCount > 0) _buildCommentsPreview(context, commentsCount),

          // Timestamp
          if (createdAt != null) _buildTimestamp(context, createdAt),
        ],
      ),
    );
  }

  List<String> _getMediaUrls() {
    final media = chirp['media'] as List<dynamic>?;
    if (media == null) return [];

    return media
        .where((m) => m['url'] != null && m['url'].toString().isNotEmpty)
        .map((m) => m['url'] as String)
        .toList();
  }

  int _getFluttersCount() => relationCount(chirp['likes'] ?? chirp['flutters']);

  int _getCommentsCount() => relationCount(chirp['comments']);

  bool _getIsLiked() {
    final isLiked = chirp['is_liked'];
    if (isLiked is List) {
      return isLiked.isNotEmpty;
    }
    return false;
  }

  Widget _buildHeader(
    BuildContext context,
    Map<String, dynamic>? profile,
    String? location,
    String? createdAt,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: () {
              final username = profile?['username'] as String?;
              if (username != null) context.go('/user/$username');
            },
            child: CircleAvatar(
              radius: SparrowConstants.avatarSizeMedium / 2,
              backgroundColor: SparrowColors.surfaceVariant,
              backgroundImage: profile?['avatar_url'] != null
                  ? CachedNetworkImageProvider(profile!['avatar_url'])
                  : null,
              child: profile?['avatar_url'] == null
                  ? Text(
                      profile?['username']?[0]?.toUpperCase() ?? '?',
                      style: const TextStyle(
                        color: SparrowColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          // Username and location
          Expanded(
            child: GestureDetector(
              onTap: () {
                final username = profile?['username'] as String?;
                if (username != null) context.go('/user/$username');
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile?['username'] ?? 'Unknown',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (location != null && location.isNotEmpty)
                    Text(
                      location,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: SparrowColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ),
          // More options
          PopupMenuButton<String>(
            icon: SvgPicture.asset(
              'assets/icons/more_vert.svg',
              width: 24,
              height: 24,
            ),
            color: SparrowColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
            ),
            onSelected: (value) async {
              if (value == 'copy_link') {
                final chirpId = chirp['id'] as String?;
                if (chirpId != null) {
                  await Clipboard.setData(
                    ClipboardData(text: 'sparrow://chirp/$chirpId'),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Link copied to clipboard')),
                  );
                }
              } else if (value == 'share') {
                onShare(chirp['id'] as String);
              } else if (value == 'not_interested') {
                onHide(chirp['id'] as String);
              } else if (value == 'report') {
                final chirpId = chirp['id'] as String?;
                if (chirpId != null) context.go('/report/chirp/$chirpId');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'copy_link',
                child: Row(
                  children: [
                    SvgPicture.asset('assets/icons/link.svg', width: 18, height: 18),
                    const SizedBox(width: 12),
                    const Text('Copy link'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    SvgPicture.asset('assets/icons/send.svg', width: 18, height: 18),
                    const SizedBox(width: 12),
                    const Text('Share'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'not_interested',
                child: Row(
                  children: [
                    const Icon(Icons.visibility_off_outlined, size: 18),
                    const SizedBox(width: 12),
                    const Text('Not interested'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    SvgPicture.asset('assets/icons/flag.svg', width: 18, height: 18),
                    const SizedBox(width: 12),
                    const Text('Report'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedia(BuildContext context, List<String> mediaUrls, bool isCarousel) {
    if (mediaUrls.isEmpty) return const SizedBox.shrink();

    if (isCarousel) {
      return _buildCarousel(context, mediaUrls);
    }

    // Single media
    final mediaUrl = mediaUrls.first;
    final mediaItem = chirp['media']?.firstWhere(
      (m) => m['url'] == mediaUrl,
      orElse: () => <String, dynamic>{},
    );
    final isVideo = mediaItem?['type'] == 'video';
    final altText = mediaItem?['alt_text'] as String?;

    return DoubleTapFlutterBurst(
      onTap: onTap,
      onDoubleTap: () {
        // Instagram parity: double-tap on media flutters the chirp.
        final fluttered = _getIsLiked();
        if (!fluttered) onFlutter(chirp['id'] as String, false);
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // Media
          Semantics(
            image: true,
            label: altText?.isNotEmpty == true ? altText : (isVideo ? 'Video' : 'Photo'),
            child: isVideo
                ? _VideoPlayerWidget(videoUrl: mediaUrl)
                : CachedNetworkImage(
                    imageUrl: mediaUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: MediaQuery.of(context).size.width,
              placeholder: (context, url) => Container(
                color: SparrowColors.surfaceVariant,
                height: MediaQuery.of(context).size.width,
                child: Center(
                  child: CircularProgressIndicator(
                    color: SparrowColors.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: SparrowColors.surfaceVariant,
                height: MediaQuery.of(context).size.width,
                child: SvgPicture.asset(
                  'assets/icons/photo_library.svg',
                  width: 64,
                  height: 64,
                  colorFilter: ColorFilter.mode(SparrowColors.textTertiary, BlendMode.srcIn),
                ),
              ),
            ),
          ),
          // Video play indicator
          if (isVideo)
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/icons/play.svg',
                  width: 32,
                  height: 32,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCarousel(BuildContext context, List<String> mediaUrls) {
    return SizedBox(
      height: MediaQuery.of(context).size.width,
      child: PageView.builder(
        itemCount: mediaUrls.length,
        itemBuilder: (context, index) {
          final mediaUrl = mediaUrls[index];
          final mediaItem = chirp['media']?.firstWhere(
            (m) => m['url'] == mediaUrl,
            orElse: () => <String, dynamic>{},
          );
          final isVideo = mediaItem?['type'] == 'video';
          final altText = mediaItem?['alt_text'] as String?;

          return DoubleTapFlutterBurst(
            key: ValueKey(mediaUrl),
            onTap: onTap,
            onDoubleTap: () {
              final fluttered = _getIsLiked();
              if (!fluttered) onFlutter(chirp['id'] as String, false);
            },
            child: Semantics(
              image: true,
              label: altText?.isNotEmpty == true ? altText : (isVideo ? 'Video' : 'Photo'),
              child: isVideo
                  ? _VideoPlayerWidget(videoUrl: mediaUrl)
                  : CachedNetworkImage(
                    imageUrl: mediaUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    placeholder: (context, url) => Container(
                      color: SparrowColors.surfaceVariant,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: SparrowColors.primary,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: SparrowColors.surfaceVariant,
                      child: SvgPicture.asset(
                        'assets/icons/photo_library.svg',
                        width: 64,
                        height: 64,
                        colorFilter: ColorFilter.mode(SparrowColors.textTertiary, BlendMode.srcIn),
                      ),
                    ),
                  ),
              ),
          );
        },
      ),
    );
  }

  Widget _buildActions(BuildContext context, int fluttersCount, int commentsCount, bool isLiked) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          // Flutter
          AnimatedActionButton(
            icon: SvgPicture.asset(
              isLiked ? 'assets/icons/heart_filled.svg' : 'assets/icons/heart.svg',
              width: 28,
              height: 28,
              colorFilter: ColorFilter.mode(
                isLiked ? SparrowColors.error : SparrowColors.textPrimary,
                BlendMode.srcIn,
              ),
            ),
            onTap: () => onFlutter(chirp['id'] as String, isLiked),
          ),
          const SizedBox(width: 4),
          // Comment
          IconButton(
            icon: SvgPicture.asset(
              'assets/icons/comment.svg',
              width: 28,
              height: 28,
            ),
            onPressed: () => onTap(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          ),
          const SizedBox(width: 4),
          // Share
          IconButton(
            icon: SvgPicture.asset(
              'assets/icons/send.svg',
              width: 28,
              height: 28,
            ),
            onPressed: () => onShare(chirp['id'] as String),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          ),
          const Spacer(),
          // Save
          AnimatedActionButton(
            icon: SvgPicture.asset(
              isSaved ? 'assets/icons/bookmark_filled.svg' : 'assets/icons/bookmark.svg',
              width: 28,
              height: 28,
              colorFilter: isSaved
                  ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                  : null,
            ),
            onTap: () => onSave(chirp['id'] as String),
          ),
        ],
      ),
    );
  }

  Widget _buildFluttersCount(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          FluttersListSheet.show(
            context,
            table: 'post_likes',
            idColumn: 'post_id',
            id: chirp['id'] as String,
          );
        },
        child: Text(
          '${_formatCount(count)} flutters',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildCaption(BuildContext context, Map<String, dynamic>? profile, String caption) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: SparrowColors.textPrimary,
            height: 1.4,
          ),
          children: [
            TextSpan(
              text: '${profile?['username'] ?? 'Unknown'} ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: caption),
          ],
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildCommentsPreview(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GestureDetector(
        onTap: () => onTap(),
        child: Text(
          'View all ${_formatCount(count)} comments',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: SparrowColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTimestamp(BuildContext context, String createdAt) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        _formatTimestamp(createdAt),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: SparrowColors.textTertiary,
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      return timeago.format(dateTime, locale: 'en_short');
    } catch (e) {
      return '';
    }
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const _VideoPlayerWidget({required this.videoUrl});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  late final VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _isInitialized = true);
          _controller.setLooping(true);
          _controller.play();
        }
      })
      ..addListener(() {
        if (_controller.value.hasError) {
          // Handle error silently
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        color: SparrowColors.surfaceVariant,
        height: MediaQuery.of(context).size.width,
        child: Center(
          child: CircularProgressIndicator(
            color: SparrowColors.primary,
            strokeWidth: 2,
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: VideoPlayer(_controller),
    );
  }
}