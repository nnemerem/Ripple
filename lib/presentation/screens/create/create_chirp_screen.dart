import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/services/supabase_service.dart';

class CreateChirpScreen extends StatefulWidget {
  const CreateChirpScreen({super.key});

  @override
  State<CreateChirpScreen> createState() => _CreateChirpScreenState();
}

class _CreateChirpScreenState extends State<CreateChirpScreen> {
  final _captionController = TextEditingController();
  final _locationController = TextEditingController();
  final List<XFile> _selectedFiles = [];
  final Map<String, TextEditingController> _altTextControllers = {};
  bool _showAltText = false;
  bool _isPosting = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    for (final controller in _altTextControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickMedia() async {
    if (_selectedFiles.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Maximum 10 items allowed'),
          backgroundColor: SparrowColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final List<XFile>? images = await _picker.pickMultiImage(
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images != null && images.isNotEmpty) {
        final remainingSlots = 10 - _selectedFiles.length;
        final toAdd = images.take(remainingSlots).toList();

        setState(() {
          _selectedFiles.addAll(toAdd);
          for (final file in toAdd) {
            _altTextControllers.putIfAbsent(file.path, TextEditingController.new);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick images: ${e.toString()}'),
            backgroundColor: SparrowColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _removeMedia(int index) {
    setState(() {
      final removed = _selectedFiles.removeAt(index);
      _altTextControllers.remove(removed.path)?.dispose();
    });
  }

  Future<void> _chirp() async {
    if (_selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one photo or video'),
          backgroundColor: SparrowColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      final currentUserId = SupabaseService().currentUser?.id;
      if (currentUserId == null) return;

      // Upload all media files
      final mediaList = <Map<String, dynamic>>[];
      for (int i = 0; i < _selectedFiles.length; i++) {
        final file = _selectedFiles[i];
        final bytes = await file.readAsBytes();
        final extension = file.path.split('.').last.toLowerCase();
        final isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(extension);
        final fileName = '${currentUserId}_${DateTime.now().millisecondsSinceEpoch}_$i.${isVideo ? 'mp4' : 'jpg'}';

        final url = await SupabaseService().uploadFile(
          bucket: SparrowConstants.bucketChirps,
          path: fileName,
          bytes: bytes,
          contentType: isVideo ? 'video/mp4' : 'image/jpeg',
        );

        if (url != null) {
          mediaList.add({
            'url': url,
            'type': isVideo ? 'video' : 'image',
            'order': i,
            if (_altTextControllers[file.path]?.text.trim().isNotEmpty == true)
              'alt_text': _altTextControllers[file.path]!.text.trim(),
          });
        }
      }

      // Create chirp
      await SupabaseService().client.from(SparrowConstants.tableChirps).insert({
        'user_id': currentUserId,
        'caption': _captionController.text.trim(),
        'location': _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        'media': mediaList,
        'post_type': mediaList.length > 1 ? 'carousel' : (mediaList.first['type'] == 'video' ? 'video' : 'image'),
        'created_at': DateTime.now().toIso8601String(),
      });

      // Update user posts count
      await SupabaseService().client.rpc('increment_posts_count', params: {'user_id': currentUserId});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chirp shared successfully!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to chirp: ${e.toString()}'),
            backgroundColor: SparrowColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text('New Chirp', style: TextStyle(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/close.svg',
            width: 26,
            height: 26,
          ),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isPosting || _selectedFiles.isEmpty ? null : _chirp,
            child: _isPosting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Share',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Media preview
          if (_selectedFiles.isNotEmpty)
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(16),
                itemCount: _selectedFiles.length + 1,
                itemBuilder: (context, index) {
                  if (index == _selectedFiles.length) {
                    // Add more button
                    return _AddMediaButton(onTap: _pickMedia);
                  }
                  return _MediaPreviewItem(
                    file: _selectedFiles[index],
                    index: index,
                    onRemove: _removeMedia,
                  );
                },
              ),
            )
          else
            _EmptyMediaPlaceholder(onTap: _pickMedia),

          if (_selectedFiles.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.accessibility_new, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Accessibility descriptions', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _showAltText = !_showAltText),
                    child: Text(_showAltText ? 'Hide' : 'Add'),
                  ),
                ],
              ),
            ),
            if (_showAltText)
              ..._selectedFiles.asMap().entries.map((entry) {
                final file = entry.value;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: _altTextControllers[file.path],
                    maxLength: 250,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Description for item ${entry.key + 1}',
                      hintText: 'Describe this image for people using screen readers',
                      border: const OutlineInputBorder(),
                      counterText: '',
                    ),
                  ),
                );
              }),
          ],

          const Divider(height: 1, color: SparrowColors.divider),

          // Caption and location
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Caption
                  TextField(
                    controller: _captionController,
                    maxLines: 8,
                    maxLength: 2200,
                    style: const TextStyle(color: SparrowColors.textPrimary, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Write a caption...',
                      hintStyle: TextStyle(color: SparrowColors.textTertiary),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Location
                  TextField(
                    controller: _locationController,
                    style: const TextStyle(color: SparrowColors.textPrimary, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Add location...',
                      hintStyle: TextStyle(color: SparrowColors.textTertiary),
                      border: InputBorder.none,
                      prefixIcon: SvgPicture.asset(
                        'assets/icons/location.svg',
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(SparrowColors.textTertiary, BlendMode.srcIn),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Hashtag suggestions
                  _buildHashtagSuggestions(),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHashtagSuggestions() {
    final hashtags = ['#photography', '#instagood', '#photooftheday', '#love', '#nature'];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: hashtags.map((tag) => ActionChip(
        label: Text(tag, style: const TextStyle(color: SparrowColors.primary)),
        backgroundColor: SparrowColors.primary.withValues(alpha: 0.1),
        side: BorderSide(color: SparrowColors.primary.withValues(alpha: 0.3)),
        onPressed: () {
          final text = _captionController.text;
          final newText = text.isEmpty ? tag : '$text $tag';
          _captionController.text = newText;
          _captionController.selection = TextSelection.collapsed(offset: newText.length);
        },
      )).toList(),
    );
  }

}

class _MediaPreviewItem extends StatefulWidget {
  final XFile file;
  final int index;
  final Function(int) onRemove;

  const _MediaPreviewItem({
    required this.file,
    required this.index,
    required this.onRemove,
  });

  @override
  State<_MediaPreviewItem> createState() => _MediaPreviewItemState();
}

class _MediaPreviewItemState extends State<_MediaPreviewItem> {
  late VideoPlayerController _controller;
  bool _isVideo = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _checkIfVideo();
  }

  void _checkIfVideo() {
    final extension = widget.file.path.split('.').last.toLowerCase();
    _isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(extension);

    if (_isVideo) {
      _controller = VideoPlayerController.file(File(widget.file.path))
        ..initialize().then((_) {
          if (mounted) {
            setState(() => _isInitialized = true);
            _controller.setLooping(true);
            _controller.play();
          }
        });
    }
  }

  @override
  void dispose() {
    if (_isVideo) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 160,
          height: 160,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
            color: SparrowColors.surfaceVariant,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
            child: _isVideo
                ? _isInitialized
                    ? VideoPlayer(_controller)
                    : Center(child: CircularProgressIndicator(color: SparrowColors.primary))
                : Image.file(
                    File(widget.file.path),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => widget.onRemove(widget.index),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: SparrowColors.error,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                'assets/icons/close.svg',
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
          ),
        ),
        if (_isVideo)
          Positioned(
            bottom: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: SvgPicture.asset(
                'assets/icons/video.svg',
                width: 12,
                height: 12,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddMediaButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddMediaButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        height: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
          border: Border.all(
            color: SparrowColors.border,
            width: 1,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: SparrowColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                'assets/icons/plus.svg',
                width: 28,
                height: 28,
                colorFilter: ColorFilter.mode(SparrowColors.primary, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add Media',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SparrowColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMediaPlaceholder extends StatelessWidget {
  final VoidCallback onTap;

  const _EmptyMediaPlaceholder({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
            border: Border.all(
              color: SparrowColors.border,
              width: 1,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: SparrowColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/icons/photo_library.svg',
                  width: 40,
                  height: 40,
                  colorFilter: ColorFilter.mode(SparrowColors.primary, BlendMode.srcIn),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add Photos or Videos',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select up to 10 photos or videos to share',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: SparrowColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}