import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/services/supabase_service.dart';

class FollowRequestsScreen extends StatefulWidget {
  const FollowRequestsScreen({super.key});

  @override
  State<FollowRequestsScreen> createState() => _FollowRequestsScreenState();
}

class _FollowRequestsScreenState extends State<FollowRequestsScreen> {
  List<Map<String, dynamic>> _requests = [];
  bool _loading = true;
  String? _error;
  final Set<String> _busyIds = {};

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final requests = await SupabaseService().getIncomingFollowRequests();
      if (mounted) setState(() => _requests = requests);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _respond(String requesterId, {required bool accept}) async {
    if (_busyIds.contains(requesterId)) return;
    setState(() => _busyIds.add(requesterId));
    try {
      if (accept) {
        await SupabaseService().acceptFollowRequest(requesterId);
      } else {
        await SupabaseService().rejectFollowRequest(requesterId);
      }
      if (mounted) {
        setState(() {
          _requests.removeWhere((request) => request['requester_id'] == requesterId);
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not ${accept ? 'accept' : 'reject'} request: $error'),
            backgroundColor: SparrowColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busyIds.remove(requesterId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(title: const Text('Follow requests')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: _loadRequests, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : _requests.isEmpty
                  ? Center(
                      child: Text(
                        'No follow requests',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: SparrowColors.textSecondary,
                            ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadRequests,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _requests.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final request = _requests[index];
                          final requester = Map<String, dynamic>.from(
                            request['requester'] as Map? ?? const {},
                          );
                          final requesterId = request['requester_id'] as String;
                          final username = requester['username'] as String? ?? 'Sparrow user';
                          final displayName = requester['display_name'] as String? ?? username;
                          final avatarUrl = requester['avatar_url'] as String?;
                          final busy = _busyIds.contains(requesterId);

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: SparrowColors.surfaceVariant,
                              backgroundImage: avatarUrl == null || avatarUrl.isEmpty
                                  ? null
                                  : CachedNetworkImageProvider(avatarUrl),
                              child: avatarUrl == null || avatarUrl.isEmpty
                                  ? Text(username.isEmpty ? '?' : username.substring(0, 1).toUpperCase())
                                  : null,
                            ),
                            title: Text(displayName),
                            subtitle: Text('@$username requested to follow you'),
                            trailing: busy
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Wrap(
                                    spacing: 4,
                                    children: [
                                      IconButton(
                                        tooltip: 'Accept follow request',
                                        onPressed: () => _respond(requesterId, accept: true),
                                        icon: const Icon(Icons.check_circle_outline),
                                        color: SparrowColors.primary,
                                      ),
                                      IconButton(
                                        tooltip: 'Reject follow request',
                                        onPressed: () => _respond(requesterId, accept: false),
                                        icon: const Icon(Icons.cancel_outlined),
                                        color: SparrowColors.textSecondary,
                                      ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    ),
    );
  }
}
