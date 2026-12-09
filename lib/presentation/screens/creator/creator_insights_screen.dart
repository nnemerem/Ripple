import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';
import 'package:sparrow/core/utils/guest_mode.dart';

/// Creator Insights — deep-dive analytics for creators.
///
/// Shows reach, impressions, engagement rate, follower demographics, and
/// content performance breakdown by type and time period.
class CreatorInsightsScreen extends StatefulWidget {
  const CreatorInsightsScreen({super.key});

  @override
  State<CreatorInsightsScreen> createState() => _CreatorInsightsScreenState();
}

class _CreatorInsightsScreenState extends State<CreatorInsightsScreen> {
  String _selectedPeriod = '7 days'; // 7 days, 30 days, 90 days

  @override
  Widget build(BuildContext context) {
    final isGuest = GuestMode.isGuestMode;

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text(
          'Insights',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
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
                  // Period selector
                  _buildPeriodSelector(),
                  const SizedBox(height: 24),

                  // Key metrics
                  _buildKeyMetrics(),
                  const SizedBox(height: 24),

                  // Content performance
                  _buildContentPerformance(),
                  const SizedBox(height: 24),

                  // Audience demographics
                  _buildAudienceDemographics(),
                  const SizedBox(height: 24),

                  // Best posting times
                  _buildBestPostingTimes(),
                ],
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
              Icons.analytics,
              size: 40,
              color: SparrowColors.textTertiary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Insights require an account',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to view your audience analytics and content performance.',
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

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SparrowColors.surface,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        border: Border.all(color: SparrowColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Text(
            'Time period',
            style: TextStyle(
              color: SparrowColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          ...const [
            ('7 days', '7d'),
            ('30 days', '30d'),
            ('90 days', '90d'),
          ].map((period) => Padding(
            padding: const EdgeInsets.only(left: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedPeriod = period.$1),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedPeriod == period.$1
                      ? SparrowColors.primary
                      : SparrowColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedPeriod == period.$1
                        ? SparrowColors.primary
                        : SparrowColors.border,
                    width: 1,
                  ),
                ),
                child: Text(
                  period.$2,
                  style: TextStyle(
                    color: _selectedPeriod == period.$1
                        ? SparrowColors.textOnPrimary
                        : SparrowColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildKeyMetrics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _InsightCard(
                title: 'Reach',
                value: '48.2K',
                subtitle: 'Unique accounts reached',
                icon: Icons.people,
                color: SparrowColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InsightCard(
                title: 'Impressions',
                value: '124.6K',
                subtitle: 'Total content views',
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
              child: _InsightCard(
                title: 'Engagement Rate',
                value: '4.2%',
                subtitle: 'Likes + comments ÷ reach',
                icon: Icons.favorite,
                color: SparrowColors.error,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _InsightCard(
                title: 'Profile Visits',
                value: '3.2K',
                subtitle: 'Visits to your profile',
                icon: Icons.person,
                color: SparrowColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContentPerformance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Content Performance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: SparrowColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            _PeriodChip(
              label: 'Chirps',
              isSelected: true,
              onTap: () {},
            ),
            _PeriodChip(
              label: 'Reels',
              isSelected: false,
              onTap: () {},
            ),
            _PeriodChip(
              label: 'Stories',
              isSelected: false,
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(4, (index) => _ContentPerformanceRow(
          title: 'Morning Routine Chirp #${index + 1}',
          reach: '${2400 + index * 600}',
          impressions: '${8600 + index * 2000}',
          engagement: '${(3.8 + index * 0.4).toStringAsFixed(1)}%',
          flutters: '${890 + index * 300}',
          comments: '${45 + index * 15}',
          rechirps: '${12 + index * 5}',
          color: index % 2 == 0 ? SparrowColors.primary : SparrowColors.secondary,
        )),
      ],
    );
  }

  Widget _buildAudienceDemographics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Audience Demographics',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DemographicCard(
                title: 'Age: 18-24',
                value: '34%',
                icon: Icons.cake,
                color: SparrowColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DemographicCard(
                title: 'Age: 25-34',
                value: '28%',
                icon: Icons.cake,
                color: SparrowColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DemographicCard(
                title: 'Top City',
                value: 'Kano',
                icon: Icons.location_city,
                color: SparrowColors.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DemographicCard(
                title: 'Gender Split',
                value: '52% / 48%',
                icon: Icons.transgender,
                color: SparrowColors.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBestPostingTimes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Best Times to Post',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(3, (index) => _PostingTimeRow(
          time: ['9:00 AM', '1:00 PM', '7:00 PM'][index],
          day: ['Mon–Fri', 'Weekends', 'Daily'][index],
          engagement: '${(4.5 - index * 0.5).toStringAsFixed(1)}%',
          barValue: 1.0 - (index * 0.25),
        )),
      ],
    );
  }
}

/// Insight metric card.
class _InsightCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _InsightCard({
    required this.title,
    required this.value,
    required this.subtitle,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '↑ 12%',
                  style: TextStyle(
                    color: SparrowColors.success,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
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
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: SparrowColors.textTertiary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Period chip for content type filter.
class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? SparrowColors.primary : SparrowColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? SparrowColors.primary : SparrowColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? SparrowColors.textOnPrimary : SparrowColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Content performance row.
class _ContentPerformanceRow extends StatelessWidget {
  final String title;
  final String reach;
  final String impressions;
  final String engagement;
  final String flutters;
  final String comments;
  final String rechirps;
  final Color color;

  const _ContentPerformanceRow({
    required this.title,
    required this.reach,
    required this.impressions,
    required this.engagement,
    required this.flutters,
    required this.comments,
    required this.rechirps,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SparrowColors.surfaceVariant,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
        border: Border.all(color: SparrowColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
            ),
            child: Icon(
              Icons.image,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: SparrowColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _MiniStat('Reach', reach, SparrowColors.textSecondary),
                    const SizedBox(width: 12),
                    _MiniStat('Impressions', impressions, SparrowColors.textSecondary),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _MiniStat('Flutters', flutters, SparrowColors.error),
                    const SizedBox(width: 12),
                    _MiniStat('Comments', comments, SparrowColors.textSecondary),
                    const SizedBox(width: 12),
                    _MiniStat('Rechirps', rechirps, SparrowColors.textSecondary),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                engagement,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Engagement',
                style: TextStyle(
                  color: SparrowColors.textTertiary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mini stat within a content row.
class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: SparrowColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

/// Demographic card.
class _DemographicCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _DemographicCard({
    required this.title,
    required this.value,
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
              Text(
                value,
                style: TextStyle(
                  color: SparrowColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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

/// Best posting time row.
class _PostingTimeRow extends StatelessWidget {
  final String time;
  final String day;
  final String engagement;
  final double barValue;

  const _PostingTimeRow({
    required this.time,
    required this.day,
    required this.engagement,
    required this.barValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SparrowColors.surface,
        borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusLarge),
        border: Border.all(color: SparrowColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Text(
            time,
            style: const TextStyle(
              color: SparrowColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            day,
            style: TextStyle(
              color: SparrowColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Container(
            width: 100,
            height: 6,
            decoration: BoxDecoration(
              color: SparrowColors.surfaceVariant,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              widthFactor: barValue,
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(
                  color: SparrowColors.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            engagement,
            style: TextStyle(
              color: SparrowColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
