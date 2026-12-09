import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Creator Dashboard — professional overview for creators.
///
/// Shows key metrics at a glance: reach, impressions, engagement, follower
/// growth, and recent content performance. Entry point to insights,
/// scheduled posts, and account switching.
class CreatorDashboardScreen extends StatefulWidget {
  const CreatorDashboardScreen({super.key});

  @override
  State<CreatorDashboardScreen> createState() => _CreatorDashboardScreenState();
}

class _CreatorDashboardScreenState extends State<CreatorDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestMode.isGuestMode;

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text(
          'Creator Dashboard',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics, color: SparrowColors.primary),
            onPressed: () => context.go(SparrowConstants.routeCreatorInsights),
          ),
        ],
      ),
      body: isGuest
          ? _buildGuestState()
          : RefreshIndicator(
              onRefresh: () async {},
              color: SparrowColors.primary,
              backgroundColor: SparrowColors.surface,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Welcome header
                  _buildWelcomeHeader(),
                  const SizedBox(height: 24),

                  // Quick stats cards
                  _buildStatsSection(),
                  const SizedBox(height: 24),

                  // Quick actions
                  _buildQuickActions(),
                  const SizedBox(height: 24),

                  // Recent content
                  _buildRecentContent(),
                  const SizedBox(height: 24),

                  // Growth trend
                  _buildGrowthTrend(),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: SparrowColors.surface,
        selectedItemColor: SparrowColors.primary,
        unselectedItemColor: SparrowColors.textSecondary,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 0:
              break;
            case 1:
              context.go(SparrowConstants.routeCreatorInsights);
              break;
            case 2:
              context.go(SparrowConstants.routeCreatorScheduled);
              break;
            case 3:
              context.go(SparrowConstants.routeAccountSwitching);
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Scheduled',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.switch_account),
            label: 'Accounts',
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
              Icons.workspace_premium,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Creator tools require an account',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to access your creator dashboard and analytics.',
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

  Widget _buildWelcomeHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, Creator',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: SparrowColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Here\u2019s how your content performed this week.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: SparrowColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: SparrowColors.surfaceVariant,
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
          ),
          child: const Icon(
            Icons.person,
            color: SparrowColors.textSecondary,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Reach',
                value: '12.4K',
                change: '+12%',
                changePositive: true,
                icon: Icons.people,
                color: SparrowColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Impressions',
                value: '48.2K',
                change: '+8%',
                changePositive: true,
                icon: Icons.remove_red_eye,
                color: SparrowColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Engagement',
                value: '4.2%',
                change: '+0.3%',
                changePositive: true,
                icon: Icons.favorite,
                color: SparrowColors.error,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'New Followers',
                value: '342',
                change: '+24%',
                changePositive: true,
                icon: Icons.person_add,
                color: SparrowColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                icon: Icons.schedule,
                title: 'Schedule Chirp',
                subtitle: 'Plan your next post',
                color: SparrowColors.primary,
                onTap: () => context.go(SparrowConstants.routeCreatorScheduled),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionTile(
                icon: Icons.analytics,
                title: 'View Insights',
                subtitle: 'Deep-dive analytics',
                color: SparrowColors.secondary,
                onTap: () => context.go(SparrowConstants.routeCreatorInsights),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                icon: Icons.switch_account,
                title: 'Switch Account',
                subtitle: 'Manage multiple profiles',
                color: SparrowColors.textSecondary,
                onTap: () => context.go(SparrowConstants.routeAccountSwitching),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionTile(
                icon: Icons.edit,
                title: 'Create Chirp',
                subtitle: 'Compose new content',
                color: SparrowColors.success,
                onTap: () => context.go(SparrowConstants.routeCreateChirp),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Content',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: SparrowColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(3, (index) => _ContentRow(
          title: 'Morning Routine Chirp',
          handle: '@creator',
          stats: '${1200 + index * 300} flutters  •  ${45 + index * 10} comments',
          thumbnailColor: index == 0 ? SparrowColors.primary : SparrowColors.surfaceVariant,
        )),
      ],
    );
  }

  Widget _buildGrowthTrend() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Follower Growth',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 140,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SparrowColors.surface,
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
            border: Border.all(color: SparrowColors.border, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '+342 followers',
                    style: const TextStyle(
                      color: SparrowColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: SparrowColors.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.trending_up, size: 12, color: SparrowColors.success),
                        SizedBox(width: 4),
                        Text(
                          'This week',
                          style: TextStyle(
                            color: SparrowColors.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) => _GrowthBar(
                    day: ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
                    value: 30 + i * 15 + (i % 2 == 0 ? 10 : 0),
                    isHighlighted: i == 6,
                  )),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stat card showing a key metric.
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String change;
  final bool changePositive;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.change,
    required this.changePositive,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SparrowColors.surface,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        border: Border.all(color: SparrowColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: (changePositive ? SparrowColors.success : SparrowColors.error)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      changePositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      size: 10,
                      color: changePositive ? SparrowColors.success : SparrowColors.error,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      change,
                      style: TextStyle(
                        color: changePositive ? SparrowColors.success : SparrowColors.error,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: SparrowColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: SparrowColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Quick action tile.
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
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
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SparrowColors.surfaceVariant,
            borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
            border: Border.all(color: SparrowColors.border, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: SparrowColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: SparrowColors.textTertiary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Recent content row.
class _ContentRow extends StatelessWidget {
  final String title;
  final String handle;
  final String stats;
  final Color thumbnailColor;

  const _ContentRow({
    required this.title,
    required this.handle,
    required this.stats,
    required this.thumbnailColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SparrowColors.surface,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        border: Border.all(color: SparrowColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: thumbnailColor,
              borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
            ),
            child: const Icon(
              Icons.image,
              color: SparrowColors.textTertiary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: SparrowColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: SparrowColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Published',
                        style: TextStyle(
                          color: SparrowColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  handle,
                  style: TextStyle(
                    color: SparrowColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stats,
                  style: TextStyle(
                    color: SparrowColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Growth bar for the trend chart.
class _GrowthBar extends StatelessWidget {
  final String day;
  final double value;
  final bool isHighlighted;

  const _GrowthBar({
    required this.day,
    required this.value,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
            width: 24,
            decoration: BoxDecoration(
              color: isHighlighted ? SparrowColors.primary : SparrowColors.surfaceVariant,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(isHighlighted ? 8 : 4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            color: SparrowColors.textTertiary,
            fontSize: 10,
            fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
