import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Account Switching — manage multiple profiles.
///
/// Switch between linked accounts, add a new account, or remove accounts.
/// Each account shows its username, display name, and verification status.
class AccountSwitchingScreen extends StatefulWidget {
  const AccountSwitchingScreen({super.key});

  @override
  State<AccountSwitchingScreen> createState() => _AccountSwitchingScreenState();
}

class _AccountSwitchingScreenState extends State<AccountSwitchingScreen> {
  int _activeAccountIndex = 0;

  late List<Map<String, dynamic>> _accounts;

  @override
  void initState() {
    super.initState();
    _accounts = [
      {
        'id': '1',
        'username': 'creator_sparrow',
        'displayName': 'Sparrow Creator',
        'avatarUrl': null,
        'isVerified': true,
        'isActive': true,
        'followers': 12400,
      },
      {
        'id': '2',
        'username': 'sparrow_drafts',
        'displayName': 'Sparrow Drafts',
        'avatarUrl': null,
        'isVerified': false,
        'isActive': false,
        'followers': 850,
      },
      {
        'id': '3',
        'username': 'sparrow_archive',
        'displayName': 'Sparrow Archive',
        'avatarUrl': null,
        'isVerified': false,
        'isActive': false,
        'followers': 2100,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestMode.isGuestMode;

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text(
          'Account Switching',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: isGuest
          ? _buildGuestState()
          : Column(
              children: [
                // Active account banner
                _buildActiveAccountBanner(),
                const SizedBox(height: 24),

                // Accounts list
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Linked Accounts',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: SparrowColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(_accounts.length, (index) =>
                          _AccountRow(account: _accounts[index], index: index)),
                      const SizedBox(height: 24),

                      // Add account
                      _AddAccountTile(),
                    ],
                  ),
                ),
              ],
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
              Icons.switch_account,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Account switching requires an account',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to link and switch between multiple profiles.',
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

  Widget _buildActiveAccountBanner() {
    final active = _accounts[_activeAccountIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: SparrowColors.brandGradient,
        ),
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: SparrowColors.textOnPrimary,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      active['username'] as String,
                      style: const TextStyle(
                        color: SparrowColors.textOnPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    if (active['isVerified'] as bool) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.verified,
                        color: SparrowColors.textOnPrimary,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  active['displayName'] as String,
                  style: TextStyle(
                    color: SparrowColors.textOnPrimary.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${active['followers']} followers  •  Active account',
                  style: TextStyle(
                    color: SparrowColors.textOnPrimary.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _AccountRow({required Map<String, dynamic> account, required int index}) {
    final isActive = account['isActive'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: SparrowColors.surface,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        border: Border.all(
          color: isActive ? SparrowColors.primary : SparrowColors.border,
          width: isActive ? 1.5 : 0.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: SparrowColors.surfaceVariant,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              (account['username'] as String)[0].toUpperCase(),
              style: const TextStyle(
                color: SparrowColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              account['username'] as String,
              style: TextStyle(
                color: SparrowColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            if (account['isVerified'] as bool) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.verified,
                color: SparrowColors.primary,
                size: 18,
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  account['displayName'] as String,
                  style: TextStyle(
                    color: SparrowColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isActive ? SparrowColors.primary : SparrowColors.textTertiary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    color: isActive ? SparrowColors.primary : SparrowColors.textTertiary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isActive)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _activeAccountIndex = index;
                    for (final acc in _accounts) {
                      acc['isActive'] = false;
                    }
                    account['isActive'] = true;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Switched to ${account['username']}'),
                      backgroundColor: SparrowColors.primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: SparrowColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Text(
                  'Switch',
                  style: TextStyle(
                    color: SparrowColors.textOnPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: SparrowColors.textSecondary, size: 20),
              onPressed: () => _showAccountOptions(account, index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _AddAccountTile() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _showAddAccountDialog,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: SparrowColors.surfaceVariant,
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
            border: Border.all(
              color: SparrowColors.border,
              width: 0.5,
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: SparrowColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_add,
                  color: SparrowColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Account',
                      style: const TextStyle(
                        color: SparrowColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Log in to another Sparrow account',
                      style: TextStyle(
                        color: SparrowColors.textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: SparrowColors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAccountOptions(Map<String, dynamic> account, int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: SparrowColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SparrowConstants.borderRadiusXLarge),
        ),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.edit,
              color: SparrowColors.textSecondary,
            ),
            title: const Text(
              'Edit Profile',
              style: TextStyle(color: SparrowColors.textPrimary),
            ),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          if (index != _activeAccountIndex)
            ListTile(
              leading: const Icon(
                Icons.remove_circle_outline,
                color: SparrowColors.error,
              ),
              title: const Text(
                'Remove Account',
                style: TextStyle(color: SparrowColors.error),
              ),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _accounts.removeAt(index);
                  if (_activeAccountIndex >= index) {
                    _activeAccountIndex = (_activeAccountIndex - 1).clamp(0, _accounts.length - 1);
                  }
                });
              },
            ),
          ListTile(
            leading: const Icon(
              Icons.close,
              color: SparrowColors.textSecondary,
            ),
            title: const Text(
              'Cancel',
              style: TextStyle(color: SparrowColors.textPrimary),
            ),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showAddAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SparrowColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusXLarge),
        ),
        title: const Text(
          'Add Account',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'To add another account, log out and sign in with a different account. '
          'Linked accounts will appear here for quick switching.',
          style: TextStyle(color: SparrowColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to login to add another account
            },
            style: ElevatedButton.styleFrom(backgroundColor: SparrowColors.primary),
            child: const Text(
              'Log Out',
              style: TextStyle(color: SparrowColors.textOnPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
