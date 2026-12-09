import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';

/// Hub screen listing all Sparrow legal policies (Settings → About → Legal).
class LegalPoliciesScreen extends StatelessWidget {
  const LegalPoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: const Text('Legal', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Text(
            'Sparrow Legal Policies',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: SparrowColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ..._policies.map((policy) => _LegalPolicyTile(
            title: policy['title']!,
            subtitle: policy['subtitle']!,
            policyKey: policy['key']!,
          )),
          const SizedBox(height: 32),
          Center(
            child: Text(
              '© 2024 ${SparrowConstants.appName}. All rights reserved.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SparrowColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static const List<Map<String, String>> _policies = [
    {
      'key': 'terms-of-service',
      'title': 'Terms of Service',
      'subtitle': 'Rules governing platform usage.',
    },
    {
      'key': 'privacy-policy',
      'title': 'Privacy Policy',
      'subtitle': 'How user information is collected and handled.',
    },
    {
      'key': 'community-guidelines',
      'title': 'Community Guidelines',
      'subtitle': 'Acceptable behaviour and prohibited content.',
    },
    {
      'key': 'cookie-policy',
      'title': 'Cookie Policy',
      'subtitle': 'Cookie and tracking practices.',
    },
    {
      'key': 'content-policy',
      'title': 'Content Policy',
      'subtitle': 'Rules for posts, images, videos and comments.',
    },
    {
      'key': 'copyright-ip-policy',
      'title': 'Copyright & Intellectual Property Policy',
      'subtitle': 'Ownership, licensing and infringement.',
    },
    {
      'key': 'account-suspension-policy',
      'title': 'Account Suspension & Termination Policy',
      'subtitle': 'Account restrictions and bans.',
    },
    {
      'key': 'reporting-appeals-policy',
      'title': 'Reporting & Appeals Policy',
      'subtitle': 'Reporting abuse and appealing decisions.',
    },
    {
      'key': 'data-deletion-policy',
      'title': 'Data Deletion Policy',
      'subtitle': 'Account deletion and personal-data removal.',
    },
    {
      'key': 'safety-policy',
      'title': 'Safety Policy',
      'subtitle': 'Harassment, impersonation, threats and harmful content.',
    },
  ];
}

/// A single legal policy row.
class _LegalPolicyTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String policyKey;

  const _LegalPolicyTile({
    required this.title,
    required this.subtitle,
    required this.policyKey,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Semantics(
        container: true,
        label: '$title. $subtitle',
        hint: 'Double tap to view $title.',
        button: true,
        child: InkWell(
          onTap: () => context.go('${SparrowConstants.routeLegalPolicy}/$policyKey'),
          borderRadius: BorderRadius.circular(SparrowConstants.borderRadiusMedium),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: SparrowColors.divider, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/article.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(SparrowColors.textSecondary, BlendMode.srcIn),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: SparrowColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/chevron_right.svg',
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(SparrowColors.textTertiary, BlendMode.srcIn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
