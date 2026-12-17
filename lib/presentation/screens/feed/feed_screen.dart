import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/config/router.dart';
import 'package:sparrow/services/supabase_service.dart';
import 'package:sparrow/core/utils/auth_guard.dart';
import 'package:sparrow/core/utils/guest_mode.dart';
import 'package:sparrow/core/services/app_preferences_service.dart';
import 'package:sparrow/core/utils/relation_count.dart';
import 'package:sparrow/core/utils/user_like_filter.dart';
import 'package:sparrow/presentation/components/story_ring.dart';
import 'package:sparrow/presentation/components/chirp_card.dart';
import 'package:sparrow/presentation/components/share_sheet.dart';
import 'package:sparrow/presentation/components/sparrow_shimmer.dart';
import 'package:sparrow/presentation/components/update_banner.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen>
    with RouteAware {
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _chirps = [];
  List<StoryUserGroup> _storyUsers = [];
  StoryUserGroup? _ownStoryUser;
  final Set<String> _viewedStoryIds = {};
  final Set<String> _savedChirpIds = {};
  final Set<String> _hiddenChirpIds = {};
  bool _isLoadingPosts = false;
  String? _postsLoadError;
  bool _isLoadingStories = true;
  bool _hasMorePosts = true;
  int _postsPage = 0;
  int _postsRequestGeneration = 0;
  static const int _postsPerPage = 10;
  int _unreadNotifications = 0;
  String _feedMode = 'for_you';

  @override
  void initState() {
    super.initState();
    _hiddenChirpIds.addAll(AppPreferencesService().hiddenChirpIds);
    _loadStories();
    _loadPosts();
    _loadSavedPosts();
    _loadUnreadNotifications();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    super.didPopNext();
    _loadUnreadNotifications();
    _loadStories();
    _loadPosts(refresh: true);
  }

  Future<void> _loadUnreadNotifications() async {
    final userId = SupabaseService().currentUser?.id;
    if (userId == null) return;

    try {
      final response = await SupabaseService().client
          .from(SparrowConstants.tableNotifications)
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);

      if (mounted) {
        setState(() => _unreadNotifications = (response as List).length);
      }
    } catch (e) {
      if (mounted) setState(() => _unreadNotifications = 0);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadStories() async {
    try {
      // Stories from followed users + current user (Instagram parity)
      final currentUserId = SupabaseService().currentUser?.id;
      if (currentUserId == null) return;

      final followsResponse = await SupabaseService().client
          .from(SparrowConstants.tableFollows)
          .select('following_id')
          .eq('follower_id', currentUserId);

      final followedIds = (followsResponse as List)
          .map((row) => row['following_id'] as String?)
          .whereType<String>()
          .toSet();
      followedIds.add(currentUserId);

      final response = await SupabaseService().client
          .from(SparrowConstants.tableStories)
          .select('''
            *,
            profiles:user_id (id, username, display_name, avatar_url)
          ''')
          .gte('expires_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: false)
          .limit(50);

      final filtered = (response as List)
          .where((story) => followedIds.contains(story['user_id']))
          .toList();

      await _loadStoryViews(currentUserId);

      if (mounted) {
        final storyUsers = _groupStoriesByUser(
          List<Map<String, dynamic>>.from(filtered),
        );
        final own = storyUsers.where((u) => u.userId == currentUserId).toList();
        _ownStoryUser = own.isNotEmpty ? own.first : null;
        _storyUsers = storyUsers.where((u) => u.userId != currentUserId).toList();
        setState(() {
          _isLoadingStories = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingStories = false);
      }
    }
  }

  /// Group stories by the person who owns them (one ring per user).
  Future<void> _loadStoryViews(String userId) async {
    try {
      final response = await SupabaseService().client
          .from(SparrowConstants.tableStoryViews)
          .select('story_id')
          .eq('user_id', userId);

      final ids = (response as List)
          .map((row) => row['story_id'] as String?)
          .whereType<String>()
          .toSet();
      if (mounted) {
        setState(() => _viewedStoryIds.addAll(ids));
      }
    } catch (_) {
      // Best effort — viewed dimming is cosmetic
    }
  }

  Future<void> _persistViewed(String storyId, String userId) async {
    try {
      await SupabaseService().client.from(SparrowConstants.tableStoryViews).insert({
        'user_id': userId,
        'story_id': storyId,
        'viewed_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Duplicate rows are expected for already-viewed stories; ignore.
    }
  }

  void _onStoryShown(Map<String, dynamic> story, String ownerId) {
    final currentUserId = SupabaseService().currentUser?.id;
    if (currentUserId == null) return;
    if (ownerId == currentUserId) return; // don't mark own stories as viewed
    final storyId = story['id'] as String?;
    if (storyId == null) return;
    if (_viewedStoryIds.contains(storyId)) return;
    setState(() => _viewedStoryIds.add(storyId));
    _persistViewed(storyId, currentUserId);
  }

  void _hideStoryUser(String userId) {
    setState(() {
      _storyUsers = _storyUsers.where((u) => u.userId != userId).toList();
    });
  }

  Future<List<Map<String, dynamic>>> _fetchUserStories(String userId) async {
    try {
      final response = await SupabaseService().client
          .from(SparrowConstants.tableStories)
          .select('''
            *,
            profiles:user_id (id, username, display_name, avatar_url)
          ''')
          .eq('user_id', userId)
          .gte('expires_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: true);
      if (response.isNotEmpty) {
        return List<Map<String, dynamic>>.from(response);
      }
    } catch (_) {
      // Fall back to the feed-loaded stories
    }
    return [];
  }

  List<StoryUserGroup> _groupStoriesByUser(List<Map<String, dynamic>> stories) {
    final byUser = <String, List<Map<String, dynamic>>>{};
    for (final story in stories) {
      final userId = story['user_id'] as String?;
      if (userId == null) continue;
      byUser.putIfAbsent(userId, () => []).add(story);
    }

    final users = <StoryUserGroup>[];
    byUser.forEach((userId, userStories) {
      final profile = userStories.first['profiles'] as Map<String, dynamic>?;
      users.add(StoryUserGroup(
        userId: userId,
        profile: profile,
        stories: userStories,
      ));
    });
    return users;
  }

  Future<void> _loadPosts({bool refresh = false}) async {
    if (_isLoadingPosts && !refresh) return;
    final requestGeneration = ++_postsRequestGeneration;

    setState(() {
      _isLoadingPosts = true;
      if (refresh) _postsLoadError = null;
    });

    if (refresh) {
      _postsPage = 0;
      _hasMorePosts = true;
    }

    try {
      final currentUserId = SupabaseService().currentUser?.id;
      if (currentUserId == null) {
        if (mounted && requestGeneration == _postsRequestGeneration) {
          setState(() => _isLoadingPosts = false);
        }
        return;
      }

      late final List<Map<String, dynamic>> newPosts;
      late final bool pageHasMore;

      if (_feedMode == 'for_you') {
        final page = await SupabaseService().getForYouPosts(
          limit: _postsPerPage + 1,
          offset: _postsPage * _postsPerPage,
        );
        pageHasMore = page.length > _postsPerPage;
        newPosts = page.take(_postsPerPage).toList();
      } else {
        final Set<String> accountIds;
        if (_feedMode == 'favorites') {
          accountIds = (await SupabaseService().getFavoriteAccountIds()).toSet();
        } else {
          final follows = await SupabaseService().client
              .from(SparrowConstants.tableFollows)
              .select('following_id')
              .eq('follower_id', currentUserId);
          accountIds = (follows as List)
              .map((row) => row['following_id'] as String?)
              .whereType<String>()
              .toSet()
            ..add(currentUserId);
        }

        if (accountIds.isEmpty) {
          if (mounted && requestGeneration == _postsRequestGeneration) {
            setState(() {
              _chirps = [];
              _hasMorePosts = false;
              _isLoadingPosts = false;
            });
          }
          return;
        }

        final response = await SupabaseService().client
            .from(SparrowConstants.tableChirps)
            .select('''
              *,
              profiles:user_id (id, username, display_name, avatar_url),
              flutters:post_likes (count),
              comments:post_comments (count),
              is_liked:post_likes (user_id)
            ''')
            .inFilter('user_id', accountIds.toList())
            .order('created_at', ascending: false)
            .range(_postsPage * _postsPerPage, (_postsPage + 1) * _postsPerPage - 1);
        newPosts = List<Map<String, dynamic>>.from(response);
        pageHasMore = newPosts.length >= _postsPerPage;
      }

      if (!mounted || requestGeneration != _postsRequestGeneration) return;

      for (final post in newPosts) {
        post['is_liked'] = filterLikesForUser(
          post['is_liked'],
          userId: currentUserId,
        );
      }

      final visiblePosts = newPosts
          .where((post) => !_hiddenChirpIds.contains(post['id'] as String?))
          .toList();
      if (mounted) {
        setState(() {
          if (refresh) {
            _chirps = visiblePosts;
          } else {
            _chirps.addAll(visiblePosts);
          }
          _hasMorePosts = pageHasMore;
          _postsPage++;
          _isLoadingPosts = false;
          _postsLoadError = null;
        });
      }
      // If every item on this page was hidden, continue to the next page so
      // the user doesn't get stuck at a blank feed despite more content.
      if (visiblePosts.isEmpty && pageHasMore && mounted) {
        await _loadPosts();
      }
    } catch (_) {
      if (mounted && requestGeneration == _postsRequestGeneration) {
        setState(() {
          _isLoadingPosts = false;
          _postsLoadError = 'Could not load posts. Check your connection and try again.';
        });
      }
    }
  }

  void _onScroll() {
    if (_postsLoadError != null) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadPosts();
    }
  }

  Future<void> _onRefresh() async {
    await _loadPosts(refresh: true);
    await _loadStories();
  }

  void _setFeedMode(String mode) {
    if (_feedMode == mode) return;
    // Invalidate any in-flight page so a slow prior feed cannot overwrite the
    // newly selected tab when its request eventually completes.
    _postsRequestGeneration++;
    setState(() {
      _isLoadingPosts = false;
      _postsLoadError = null;
      _feedMode = mode;
      _chirps = [];
      _postsPage = 0;
      _hasMorePosts = true;
    });
    _loadPosts(refresh: true);
  }

  Widget _buildFeedModeSelector() {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        children: [
          ChoiceChip(
            label: const Text('For You'),
            selected: _feedMode == 'for_you',
            onSelected: (_) => _setFeedMode('for_you'),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Following'),
            selected: _feedMode == 'following',
            onSelected: (_) => _setFeedMode('following'),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            avatar: const Icon(Icons.star_rounded, size: 17, color: Color(0xFFFFB400)),
            label: const Text('Favorites'),
            selected: _feedMode == 'favorites',
            onSelected: (_) => _setFeedMode('favorites'),
          ),
          if (_feedMode == 'favorites')
            IconButton(
              tooltip: 'Manage Favorites',
              onPressed: () => context.go(SparrowConstants.routeFavorites),
              icon: const Icon(Icons.tune),
            ),
        ],
      ),
    );
  }

  void _onFlutterChirp(String chirpId, bool currentlyFluttered) {
    AuthGuard.run(context, onAuthenticated: () async {
      try {
        final currentUserId = SupabaseService().currentUser!.id;
        final chirpIndex = _chirps.indexWhere((p) => p['id'] == chirpId);
        final chirp = chirpIndex != -1 ? _chirps[chirpIndex] : null;
        final ownerId = chirp?['user_id'] as String?;

        if (currentlyFluttered) {
          await SupabaseService().client
              .from('post_likes')
              .delete()
              .eq('post_id', chirpId)
              .eq('user_id', currentUserId);
        } else {
          await SupabaseService().client.from('post_likes').insert({
            'post_id': chirpId,
            'user_id': currentUserId,
            'created_at': DateTime.now().toIso8601String(),
          });

          // Notify the chirp owner (skip self-flutters)
          if (ownerId != null && ownerId != currentUserId) {
            try {
              final myProfile = await SupabaseService().getProfile(currentUserId);
              final myUsername = myProfile?['username'] as String?;
              if (myUsername != null) {
                await SupabaseService().createNotification(
                  targetUserId: ownerId,
                  type: 'post_like',
                  title: '@$myUsername',
                  body: 'fluttered your chirp',
                  data: {'actor_id': currentUserId, 'post_id': chirpId},
                );
              }
            } catch (_) {
              // Notification is best effort
            }
          }
        }

        // Optimistic update
        setState(() {
          final index = _chirps.indexWhere((p) => p['id'] == chirpId);
          if (index != -1) {
            final count = relationCount(
              _chirps[index]['likes'] ?? _chirps[index]['flutters'],
            );
            _chirps[index]['likes'] = {'count': currentlyFluttered ? count - 1 : count + 1};
            _chirps[index]['is_liked'] = currentlyFluttered
                ? <Map<String, dynamic>>[]
                : [
                    {'user_id': SupabaseService().currentUser!.id}
                  ];
          }
        });
      } catch (e) {
        if (mounted) {
          setState(() {});
        }
      }
    }, actionName: 'flutter');
  }

  Future<void> _loadSavedPosts() async {
    final userId = SupabaseService().currentUser?.id;
    if (userId == null) return;

    try {
      final response = await SupabaseService().client
          .from(SparrowConstants.tableSavedChirps)
          .select('post_id')
          .eq('user_id', userId);

      if (mounted) {
        setState(() {
          _savedChirpIds.addAll(
            (response as List)
                .map((row) => row['post_id'] as String?)
                .whereType<String>(),
          );
        });
      }
    } catch (e) {
      // Saved-posts state is best effort; the UI keeps working
    }
  }

  void _onSaveChirp(String chirpId) {
    AuthGuard.run(context, onAuthenticated: () async {
      final userId = SupabaseService().currentUser?.id;
      if (userId == null) return;

      final isSaved = _savedChirpIds.contains(chirpId);
      try {
        if (isSaved) {
          await SupabaseService().client
              .from(SparrowConstants.tableSavedChirps)
              .delete()
              .eq('user_id', userId)
              .eq('post_id', chirpId);
        } else {
          await SupabaseService().client.from(SparrowConstants.tableSavedChirps).upsert({
            'user_id': userId,
            'post_id': chirpId,
            'created_at': DateTime.now().toIso8601String(),
          });
        }
        if (!isSaved) {
          final post = _chirps.firstWhere(
            (item) => item['id'] == chirpId,
            orElse: () => <String, dynamic>{},
          );
          final caption = post['caption'] as String?;
          if (caption != null && caption.trim().length >= 2) {
            SupabaseService()
                .recordRecommendationSignal(caption, signalType: 'save')
                .catchError((_) {});
          }
        }
        if (mounted) {
          setState(() {
            if (isSaved) {
              _savedChirpIds.remove(chirpId);
            } else {
              _savedChirpIds.add(chirpId);
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isSaved ? 'Chirp unsaved' : 'Chirp saved'),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to update saved chirp'),
              backgroundColor: SparrowColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }, actionName: 'save');
  }

  Future<void> _onHideChirp(String chirpId) async {
    final index = _chirps.indexWhere((post) => post['id'] == chirpId);
    if (index < 0) return;
    final hiddenPost = _chirps[index];

    setState(() {
      _hiddenChirpIds.add(chirpId);
      _chirps.removeAt(index);
    });

    try {
      await AppPreferencesService().setHiddenChirpIds(_hiddenChirpIds);
    } catch (_) {
      if (mounted) {
        setState(() {
          _hiddenChirpIds.remove(chirpId);
          _chirps.insert(index.clamp(0, _chirps.length).toInt(), hiddenPost);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not hide this post. Try again.')),
        );
      }
      return;
    }

    var syncedToAccount = false;
    if (SupabaseService().currentUser != null) {
      try {
        await SupabaseService().markPostNotInterested(chirpId);
        syncedToAccount = true;
      } catch (_) {
        // Device-local hiding still works if backend feedback is unavailable.
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          syncedToAccount
              ? 'Post hidden. We’ll use this feedback to improve your For You feed.'
              : 'Post hidden from your feed on this device.',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _restoreHiddenChirp(chirpId, hiddenPost, index),
        ),
      ),
    );
  }

  Future<void> _restoreHiddenChirp(
    String chirpId,
    Map<String, dynamic> post,
    int originalIndex,
  ) async {
    setState(() {
      _hiddenChirpIds.remove(chirpId);
      _chirps.insert(originalIndex.clamp(0, _chirps.length).toInt(), post);
    });
    try {
      await AppPreferencesService().setHiddenChirpIds(_hiddenChirpIds);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hiddenChirpIds.add(chirpId);
        _chirps.removeWhere((item) => item['id'] == chirpId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not undo this change.')),
      );
      return;
    }

    final hasAccount = SupabaseService().currentUser != null;
    var syncedToAccount = false;
    if (hasAccount) {
      try {
        await SupabaseService().undoPostNotInterested(chirpId);
        syncedToAccount = true;
      } catch (_) {
        // The local undo remains applied; remote preference can be retried later.
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            syncedToAccount
                ? 'Post restored and For You feedback removed.'
                : hasAccount
                    ? 'Post restored on this device; account feedback could not be removed.'
                    : 'Post restored on this device.',
          ),
        ),
      );
    }
  }

  void _onSharePost(String chirpId) {
    AuthGuard.run(context, onAuthenticated: () {
      final chirp = _chirps.firstWhere(
        (p) => p['id'] == chirpId,
        orElse: () => <String, dynamic>{},
      );
      final author = chirp['profiles'] is Map ? (chirp['profiles'] as Map)['username'] : null;
      final caption = chirp['caption'] as String?;
      final text = author != null
          ? 'Check out this chirp by @$author on Sparrow!'
          : 'Check out this chirp on Sparrow!';
      if (caption != null && caption.trim().length >= 2) {
        SupabaseService()
            .recordRecommendationSignal(caption, signalType: 'share')
            .catchError((_) {});
      }

      ShareSheet.show(
        context,
        link: 'sparrow://chirp/$chirpId',
        caption: caption,
        shareText: text,
      );
    }, actionName: 'share');
  }

  Future<void> _openStoryViewer(StoryUserGroup storyUser) async {
    // Fresh stories for the tapped user so the viewer is current
    var fresh = await _fetchUserStories(storyUser.userId);
    if (fresh.isEmpty) {
      fresh = List<Map<String, dynamic>>.from(storyUser.stories);
    }

    // Build the browsing groups: own group first (Instagram parity), then the rest.
    final groups = <StoryUserGroup>[];
    if (_ownStoryUser != null) {
      final ownStories = _ownStoryUser!.userId == storyUser.userId && fresh.isNotEmpty
          ? fresh
          : _ownStoryUser!.stories;
      if (ownStories.isNotEmpty) {
        groups.add(StoryUserGroup(
          userId: _ownStoryUser!.userId,
          profile: _ownStoryUser!.profile,
          stories: ownStories,
        ));
      }
    }
    for (final u in _storyUsers) {
      final stories = u.userId == storyUser.userId ? fresh : u.stories;
      if (stories.isEmpty) continue;
      groups.add(StoryUserGroup(userId: u.userId, profile: u.profile, stories: stories));
    }

    if (groups.isEmpty || !mounted) return;

    // Sort stories chronologically (oldest first) within every group
    final sortedGroups = <StoryUserGroup>[];
    for (final g in groups) {
      final sorted = List<Map<String, dynamic>>.from(g.stories)
        ..sort((a, b) {
          final ac = (a['created_at'] as String?) ?? '';
          final bc = (b['created_at'] as String?) ?? '';
          return ac.compareTo(bc);
        });
      sortedGroups.add(StoryUserGroup(
        userId: g.userId,
        profile: g.profile,
        stories: sorted,
      ));
    }

    // Resolve the flat starting index for the tapped user
    int start = 0;
    int targetStart = 0;
    for (var i = 0; i < sortedGroups.length; i++) {
      if (sortedGroups[i].userId == storyUser.userId) {
        targetStart = start;
        break;
      }
      start += sortedGroups[i].stories.length;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryViewer(
          groups: sortedGroups,
          initialIndex: targetStart,
          currentUserId: SupabaseService().currentUser?.id,
          onStoryShown: _onStoryShown,
          onHideGroup: (userId) {
            _hideStoryUser(userId);
            Navigator.of(context).pop();
          },
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: SparrowColors.primary,
        backgroundColor: SparrowColors.surface,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Update banner (if a newer release is published)
            const SliverToBoxAdapter(
              child: UpdateBanner(),
            ),
            // Stories bar
            if (_isLoadingStories)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: 8,
                    itemBuilder: (context, index) => _buildStorySkeleton(),
                  ),
                ),
              )
            else if (_storyUsers.isNotEmpty)
              SliverToBoxAdapter(child: _buildStoriesBar()),

            // Following / Favorites feed switcher
            SliverToBoxAdapter(child: _buildFeedModeSelector()),

            // Posts feed
            _chirps.isEmpty && !_isLoadingPosts
                ? SliverFillRemaining(
                    child: _postsLoadError == null
                        ? _buildEmptyState()
                        : _buildPostsErrorState(),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == _chirps.length) {
                          if (_isLoadingPosts) return _buildLoadingPost();
                          if (_postsLoadError != null) return _buildPostsRetryFooter();
                          return _hasMorePosts ? const SizedBox.shrink() : _buildEndOfFeed();
                        }
                        return ChirpCard(
                          chirp: _chirps[index],
                          isSaved: _savedChirpIds.contains(_chirps[index]['id'] as String?),
                          onFlutter: _onFlutterChirp,
                          onSave: _onSaveChirp,
                          onShare: _onSharePost,
                          onHide: _onHideChirp,
                          onTap: () => context.go(
                            '${SparrowConstants.routeFeed}/chirp/${_chirps[index]['id']}',
                          ),
                        );
                      },
                      childCount: _chirps.length + 1,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: SparrowColors.brandGradient,
        ).createShader(bounds),
        child: const Text(
          SparrowConstants.appName,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w400,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: SvgPicture.asset(
                'assets/icons/notification.svg',
                width: 28,
                height: 28,
              ),
              tooltip: 'Notifications',
              onPressed: () => context.go(SparrowConstants.routeNotifications),
            ),
            if (_unreadNotifications > 0)
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: SparrowColors.error,
                    borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusFull),
                  ),
                  child: Text(
                    _unreadNotifications > 99 ? '99+' : '$_unreadNotifications',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        IconButton(
          icon: SvgPicture.asset(
            'assets/icons/video.svg',
            width: 28,
            height: 28,
          ),
          tooltip: 'Reels',
          onPressed: () => context.go(SparrowConstants.routeReels),
        ),
        IconButton(
          icon: SvgPicture.asset(
            'assets/icons/send.svg',
            width: 28,
            height: 28,
          ),
          onPressed: () => context.go(SparrowConstants.routeDms),
        ),
      ],
    );
  }

  Widget _buildStoriesBar() {
    final currentUserId = SupabaseService().currentUser?.id;
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _storyUsers.length + 1, // +1 for own ring (add button or own story)
        itemBuilder: (context, index) {
          if (index == 0) {
            // Own ring: show the real own-story ring when you have stories,
            // otherwise the add-story button (Instagram parity).
            if (_ownStoryUser != null) {
              final ownProfile = _ownStoryUser!.profile;
              return StoryRing(
                username: ownProfile?['username'] ?? 'Your Story',
                displayName: ownProfile?['display_name'] ?? 'You',
                avatarUrl: ownProfile?['avatar_url'],
                hasStory: true,
                isOwnStory: true,
                isViewed: false,
                onTap: () => _openStoryViewer(_ownStoryUser!),
              );
            }
            return _buildAddStoryButton();
          }
          final storyUser = _storyUsers[index - 1];
          final profile = storyUser.profile;
          final isViewed = storyUser.stories.every(
            (s) => _viewedStoryIds.contains(s['id'] as String?),
          );
          return StoryRing(
            username: profile?['username'] ?? 'Unknown',
            displayName: profile?['display_name'] ?? 'Unknown',
            avatarUrl: profile?['avatar_url'],
            hasStory: true,
            isOwnStory: storyUser.userId == currentUserId,
            isViewed: isViewed,
            onTap: () => _openStoryViewer(storyUser),
          );
        },
      ),
    );
  }

  Widget _buildAddStoryButton() {
    final currentUser = SupabaseService().currentUser;
    final profile = currentUser != null
        ? SupabaseService().getProfile(currentUser.id)
        : null;

    return FutureBuilder<Map<String, dynamic>?>(
      future: profile,
      builder: (context, snapshot) {
        final avatarUrl = snapshot.data?['avatar_url'];
        final isGuest = GuestMode.isGuestMode;
        return StoryRing(
          username: 'Your Story',
          displayName: snapshot.data?['display_name'] ?? 'You',
          avatarUrl: avatarUrl,
          hasStory: false,
          isAddButton: true,
          onTap: () {
            if (isGuest) {
              AuthGuard.run(context, onAuthenticated: () {}, actionName: 'create_story');
              return;
            }
            context.go(SparrowConstants.routeCreateStory);
          },
        );
      },
    );
  }

  Widget _buildStorySkeleton() {
    return Container(
      width: 68,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          SparrowShimmer(
            shape: BoxShape.circle,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SparrowColors.surfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SparrowShimmer(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: double.infinity,
              height: 12,
              decoration: BoxDecoration(
                color: SparrowColors.surfaceVariant,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: SparrowColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              _postsLoadError!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: SparrowColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _loadPosts(refresh: true),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostsRetryFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              'Could not load more posts.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SparrowColors.textSecondary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => _loadPosts(),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
              child: SvgPicture.asset(
                'assets/icons/photo_library.svg',
                width: 40,
                height: 40,
                colorFilter: ColorFilter.mode(SparrowColors.textTertiary, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _feedMode == 'favorites'
                  ? 'No Favorites posts yet'
                  : _feedMode == 'for_you'
                      ? 'Your feed is getting ready'
                      : 'No posts yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: SparrowColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _feedMode == 'favorites'
                  ? 'Add accounts to Favorites to see their posts here.'
                  : _feedMode == 'for_you'
                      ? 'Explore Sparrow and connect with people to get recommendations.'
                      : 'Follow people to see their posts here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: SparrowColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go(
                _feedMode == 'favorites'
                    ? SparrowConstants.routeFavorites
                    : SparrowConstants.routeExplore,
              ),
              icon: SvgPicture.asset('assets/icons/search.svg', width: 20, height: 20),
              label: Text(
                _feedMode == 'favorites'
                    ? 'Manage Favorites'
                    : _feedMode == 'for_you'
                        ? 'Explore'
                        : 'Explore People',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingPost() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          // Header skeleton
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                SparrowShimmer(
                  shape: BoxShape.circle,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: SparrowColors.surfaceVariant,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SparrowShimmer(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: 100,
                        height: 14,
                        decoration: BoxDecoration(
                          color: SparrowColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SparrowShimmer(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        width: 60,
                        height: 12,
                        decoration: BoxDecoration(
                          color: SparrowColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Image skeleton
          SparrowShimmer(
            child: Container(
              width: double.infinity,
              color: SparrowColors.surfaceVariant,
              height: MediaQuery.of(context).size.width,
            ),
          ),
          // Actions skeleton
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: List.generate(4, (index) => Expanded(
                child: SparrowShimmer(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    height: 24,
                    decoration: BoxDecoration(
                      color: SparrowColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              )),
            ),
          ),
          // Caption skeleton
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(3, (index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SparrowShimmer(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    width: double.infinity,
                    height: 14,
                    decoration: BoxDecoration(
                      color: SparrowColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEndOfFeed() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Text(
          'You\'re all caught up!',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: SparrowColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

