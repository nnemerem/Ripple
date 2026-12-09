import 'package:flutter/material.dart';
import 'package:sparrow/config/theme.dart';
import 'package:sparrow/config/constants.dart';

/// Displays the full text of a single Sparrow legal policy.
class LegalPolicyDetailScreen extends StatelessWidget {
  final String policyKey;

  const LegalPolicyDetailScreen({super.key, required this.policyKey});

  @override
  Widget build(BuildContext context) {
    final policy = _policies[policyKey];
    if (policy == null) {
      return Scaffold(
        backgroundColor: SparrowColors.background,
        appBar: AppBar(
          title: const Text('Legal', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        body: const Center(
          child: Text('Policy not found.', style: TextStyle(color: SparrowColors.textPrimary)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: SparrowColors.background,
      appBar: AppBar(
        title: Text(policy['title']!, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            policy['title']!,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: SparrowColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            policy['subtitle']!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SparrowColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ..._buildSections(context, policy['sections']!),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Effective date: 22 November 2024\n'
              '© 2024 ${SparrowConstants.appName}. All rights reserved.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: SparrowColors.textTertiary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _buildSections(BuildContext context, String sectionsJson) {
    // Sections are stored as a simple delimited string: "Heading||body||Heading||body"
    final parts = sectionsJson.split('||');
    final widgets = <Widget>[];
    for (var i = 0; i < parts.length; i += 2) {
      final heading = parts[i];
      final body = parts[i + 1];
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                heading,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SparrowColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: SparrowColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return widgets;
  }

  static final Map<String, Map<String, String>> _policies = {
    'terms-of-service': {
      'title': 'Terms of Service',
      'subtitle': 'Rules governing platform usage.',
      'sections':
          'Acceptance of Terms||'
          'Welcome to Sparrow. These Terms of Service (\"Terms\") govern your use of the Sparrow '
          'platform, including our mobile app, website, and all associated services (collectively, '
          '\"Sparrow\" or \"the Platform\"). By accessing or using Sparrow, you agree to be bound by '
          'these Terms, our Privacy Policy, Community Guidelines, and all other policies referenced '
          'herein. If you do not agree, you may not use Sparrow.\n\n'
          'Eligibility||'
          'You must be at least 13 years old to use Sparrow. If you are between 13 and the age of '
          'majority in your jurisdiction, you must have parental or guardian consent to use the '
          'Platform. By using Sparrow, you represent and warrant that you meet these age '
          'requirements and have the legal capacity to enter into these Terms.\n\n'
          'Account Registration||'
          'To access certain features of Sparrow, you must create an account. You agree to provide '
          'accurate, current, and complete information during registration and to keep your account '
          'information updated. You are responsible for maintaining the confidentiality of your '
          'account credentials and for all activities that occur under your account. Notify us '
          'immediately of any unauthorised use or security breach.\n\n'
          'User Conduct||'
          'You agree not to use Sparrow to: (a) violate any law or regulation; (b) harass, abuse, '
          'or harm others; (c) post content that is unlawful, threatening, abusive, obscene, or '
          'objectionable; (d) impersonate any person or entity; (e) interfere with or disrupt the '
          'Platform; (f) use automated means to scrape, crawl, or collect data from Sparrow; or '
          '(g) attempt to reverse-engineer or derive source code from our software.\n\n'
          'Intellectual Property License||'
          'Sparrow and all content, features, and functionality on the Platform are owned by Sparrow '
          'or its licensors and are protected by copyright, trademark, and other laws. Except as '
          'expressly permitted, you may not modify, distribute, or create derivative works of any '
          'part of Sparrow without our prior written consent.\n\n'
          'User Content||'
          'You retain ownership of content you post to Sparrow. By posting content, you grant Sparrow '
          'a non-exclusive, royalty-free, transferable, sub-licensable, worldwide licence to use, '
          'host, store, reproduce, modify, create derivative works, communicate, publish, publicly '
          'perform, publicly display, and distribute your content for the purpose of operating and '
          'improving Sparrow. You represent that you have all rights necessary to grant this licence.\n\n'
          'Prohibited Uses||'
          'You may not use Sparrow to: post spam or unsolicited commercial content; engage in '
          'coordinated inauthentic behaviour; buy or sell followers, flutters, or engagement; '
          'circumvent security measures; or facilitate illegal activities. We reserve the right to '
          'remove content and terminate accounts that violate these prohibitions.\n\n'
          'Termination||'
          'We may suspend or terminate your account and access to Sparrow at any time, without notice '
          'or liability, for any reason, including violation of these Terms. Upon termination, all '
          'rights granted to you under these Terms cease immediately.\n\n'
          'Disclaimer of Warranties||'
          'Sparrow is provided on an \"as is\" and \"as available\" basis without warranties of any '
          'kind, whether express or implied, including warranties of merchantability, fitness for a '
          'particular purpose, title, or non-infringement. We do not warrant that Sparrow will be '
          'uninterrupted, error-free, secure, or free of viruses or other harmful components.\n\n'
          'Limitation of Liability||'
          'To the fullest extent permitted by law, Sparrow and its affiliates, officers, directors, '
          'employees, and agents shall not be liable for any indirect, incidental, special, '
          'consequential, or punitive damages, or any loss of profits or revenues, whether incurred '
          'directly or indirectly, arising from your use of or inability to use Sparrow.\n\n'
          'Indemnification||'
          'You agree to defend, indemnify, and hold harmless Sparrow and its affiliates from and '
          'against any claims, liabilities, damages, losses, or expenses (including reasonable '
          'attorneys\u2019 fees) arising out of your use of Sparrow, your violation of these Terms, or '
          'your violation of any rights of another party.\n\n'
          'Governing Law||'
          'These Terms shall be governed by and construed in accordance with the laws of the '
          'jurisdiction in which Sparrow is incorporated, without regard to conflict of law '
          'principles. Any disputes arising under these Terms shall be resolved in the competent '
          'courts of that jurisdiction.\n\n'
          'Changes to These Terms||'
          'We may revise these Terms from time to time. The most current version will always be '
          'available on this page. We will notify you of material changes via the Platform or by '
          'email. Your continued use of Sparrow after changes become effective constitutes '
          'acceptance of the revised Terms.\n\n'
          'Contact Information||'
          'If you have questions about these Terms, please contact us at legal@sparrow.example.',
    },
    'privacy-policy': {
      'title': 'Privacy Policy',
      'subtitle': 'How user information is collected and handled.',
      'sections':
          'Introduction||'
          'This Privacy Policy explains how Sparrow collects, uses, discloses, and protects your '
          'personal information when you use our platform. We are committed to protecting your '
          'privacy and being transparent about our data practices.\n\n'
          'Information We Collect||'
          'Information you provide: account details (username, email, display name, bio, profile '
          'picture), content you post (chirps, reels, stories, comments, direct messages), and '
          'communications with support.\n\n'
          'Information collected automatically: device information (type, operating system, unique '
          'device identifiers), IP address, browser type, usage data, and cookies and similar '
          'technologies.\n\n'
          'Information from others: content others share about you (mentions, tags, comments, '
          'photos you appear in) and contact information if others upload their contacts.\n\n'
          'How We Use Your Information||'
          'To provide and operate the Platform; to personalise your experience and recommend '
          'content; to communicate with you about your account and service updates; to prevent '
          'fraud, spam, and abuse; to enforce our policies; and to improve and develop Sparrow.\n\n'
          'Sharing and Disclosure||'
          'We do not sell your personal information. We may share information with: service '
          'providers who process data on our behalf; other users when you post content publicly; '
          'law enforcement or legal authorities when required by law; and in connection with a '
          'merger, acquisition, or sale of assets.\n\n'
          'Cookies and Tracking Technologies||'
          'We use cookies, web beacons, and similar technologies to recognise you, remember your '
          'preferences, analyse usage, and prevent fraud. You can control cookies through your '
          'browser or device settings, though some features may not work if you disable them.\n\n'
          'Your Rights and Choices||'
          'You may: access, correct, or delete your personal information; export your data; '
          'withdraw consent where processing is based on consent; object to processing for direct '
          'marketing; and lodge a complaint with a supervisory authority. Exercise these rights via '
          'Settings → Privacy or by contacting us.\n\n'
          'Data Security||'
          'We implement appropriate technical and organisational measures to protect your personal '
          'information against unauthorised access, alteration, disclosure, or destruction. '
          'However, no method of transmission over the internet or electronic storage is 100% '
          'secure, and we cannot guarantee absolute security.\n\n'
          'Data Retention||'
          'We retain your personal information for as long as necessary to provide Sparrow, comply '
          'with our legal obligations, resolve disputes, and enforce our agreements. When you '
          'delete your account, we will delete or anonymise your personal information except where '
          'retention is required by law.\n\n'
          'Children\u2019s Privacy||'
          'Sparrow is not intended for children under 13. If we learn that we have collected '
          'personal information from a child under 13 without parental consent, we will delete that '
          'information promptly.\n\n'
          'International Data Transfers||'
          'Your information may be transferred to, stored on, and processed by computers located '
          'outside your jurisdiction, where data protection laws may differ. By using Sparrow, you '
          'consent to such transfers.\n\n'
          'Changes to This Policy||'
          'We may update this Privacy Policy from time to time. The updated version will be posted '
          'on this page with a revised effective date. Your continued use of Sparrow constitutes '
          'acceptance of the changes.\n\n'
          'Contact Us||'
          'If you have questions about this Privacy Policy or our data practices, please contact us '
          'at privacy@sparrow.example.',
    },
    'community-guidelines': {
      'title': 'Community Guidelines',
      'subtitle': 'Acceptable behaviour and prohibited content.',
      'sections':
          'Introduction||'
          'Sparrow is a visual social platform built for creativity, connection, and self-expression. '
          'These Community Guidelines describe the behaviour we expect from everyone who uses Sparrow, '
          'and the content that is not allowed on our platform. By using Sparrow you agree to follow '
          'these guidelines, which apply to all chirps, reels, stories, comments, direct messages, '
          'profile information, and any other content you share.\n\n'
          'Be respectful||'
          'Treat other people with kindness and respect. Do not harass, bully, intimidate, or '
          'target other users with unwanted attention. Hate speech, slurs, and dehumanising language '
          'based on race, ethnicity, national origin, religion, caste, sex, gender, gender identity, '
          'sexual orientation, age, disability, or serious disease are strictly prohibited.\n\n'
          'Prohibited content||'
          'You must not post, share, or link to content that includes: graphic violence or gore; '
          'animal cruelty; sexually explicit content; non-consensual intimate imagery; content that '
          'promotes self-harm or eating disorders; illegal activities or regulated goods; '
          'misinformation that could cause real-world harm; or content that infringes the intellectual property rights of others '
          'intellectual property rights.\n\n'
          'Authenticity||'
          'Do not impersonate other people, brands, or public figures. Do not create fake accounts, '
          'spam, or engage in coordinated inauthentic behaviour. Use your real identity and represent '
          'yourself truthfully.\n\n'
          'Enforcement||'
          'Violations of these guidelines may result in content removal, account restrictions, '
          'suspension, or termination, depending on the severity and frequency of the violation. '
          'See our Account Suspension & Termination Policy and Reporting & Appeals Policy for more '
          'details.',
    },
    'cookie-policy': {
      'title': 'Cookie Policy',
      'subtitle': 'Cookie and tracking practices.',
      'sections':
          'What are cookies||'
          'Cookies are small text files placed on your device when you visit our website or use our '
          'app. They help us remember your preferences, keep you signed in, understand how you use '
          'Sparrow, and show you relevant content and advertisements.\n\n'
          'Types of cookies we use||'
          'Strictly necessary cookies: required for the site and app to function (e.g. session '
          'management, security, fraud prevention). Performance and analytics cookies: help us '
          'understand how visitors interact with Sparrow so we can improve it. Functional cookies: '
          'remember your settings and choices (e.g. language, theme). Targeting and advertising '
          'cookies: used to deliver personalised ads and measure ad effectiveness, including by '
          'trusted partners.\n\n'
          'Third-party cookies||'
          'We may allow trusted service providers (including analytics and advertising partners) to '
          'place cookies on your device. These third parties are subject to their own privacy '
          'policies.\n\n'
          'Managing cookies||'
          'You can control cookies through your browser or device settings. You may block or delete '
          'cookies, but some features of Sparrow may not work properly if you do. You can also opt '
          'out of targeted advertising through your device advertising settings.\n\n'
          'Changes||'
          'We may update this Cookie Policy from time to time. Changes are effective when posted.',
    },
    'content-policy': {
      'title': 'Content Policy',
      'subtitle': 'Rules for posts, images, videos and comments.',
      'sections':
          'What this covers||'
          'This Content Policy applies to all content you create, upload, share, or interact with on '
          'Sparrow, including chirps, images, videos, reels, stories, comments, captions, hashtags, '
          'and direct messages.\n\n'
          'Your responsibility||'
          'You are responsible for the content you post. Only share content you have the rights to, '
          'or that you are otherwise authorised to share. Do not post content that is false, '
          'misleading, deceptive, or likely to cause harm.\n\n'
          'Images and videos||'
          'Images and videos must not contain nudity or sexual content, graphic violence, hate '
          'symbols, or illegal activities. Do not share private images of other people without their '
          'consent. Content that sexualises or exploits minors is strictly prohibited and will be '
          'reported to the appropriate authorities.\n\n'
          'Comments||'
          'Comments must follow the same rules as other content. Do not use comments to harass, '
          'spam, or bully other users. Creators can use Hidden Words and Comment Filters to control '
          'who can comment on their chirps and reels.\n\n'
          'Spam and manipulation||'
          'Do not post repetitive or unsolicited content, artificially inflate engagement, or use '
          'automation to interact with other users. Misleading hashtags, captions, or links are '
          'prohibited.\n\n'
          'Enforcement||'
          'Content that violates this policy may be removed, age-restricted, or downranked. Repeat '
          'violators may have their accounts restricted or terminated.',
    },
    'copyright-ip-policy': {
      'title': 'Copyright & Intellectual Property Policy',
      'subtitle': 'Ownership, licensing and infringement.',
      'sections':
          'Your content||'
          'You retain ownership of the content you create and share on Sparrow. By posting content, '
          'you grant Sparrow a non-exclusive, royalty-free, worldwide licence to use, host, store, '
          'reproduce, modify, create derivative works, communicate, publish, publicly perform, '
          'publicly display, and distribute your content for the purpose of operating and improving '
          'Sparrow.\n\n'
          'Content you do not own||'
          'Do not upload or share content that you do not own or have permission to use. This '
          'includes music, videos, images, artwork, and text belonging to others. Providing '
          'attribution does not substitute for permission.\n\n'
          'Copyright infringement||'
          'If you believe your copyrighted work has been used on Sparrow without authorisation, you '
          'may submit a takedown notice to our designated copyright agent. We will respond to valid '
          'notices by removing or disabling access to the allegedly infringing content.\n\n'
          'Repeat infringers||'
          'Accounts that repeatedly infringe copyright or other intellectual property rights will be '
          'terminated in accordance with applicable law.\n\n'
          'Counter-notices||'
          'If your content was removed in error, you may submit a counter-notice. We will restore '
          'content where appropriate and notify the original claimant.',
    },
    'account-suspension-policy': {
      'title': 'Account Suspension & Termination Policy',
      'subtitle': 'Account restrictions and bans.',
      'sections':
          'When we restrict or suspend accounts||'
          'We may restrict, suspend, or terminate accounts that violate our Community Guidelines, '
          'Content Policy, Terms of Service, or applicable law. This includes posting prohibited '
          'content, harassing other users, impersonation, spam, copyright infringement, or '
          'coordinated inauthentic behaviour.\n\n'
          'Types of enforcement||'
          'Warning: a notification that your content or behaviour violated our rules. Content '
          'removal: specific posts or comments are removed. Account suspension: temporary loss of '
          'access to your account, with limited or no ability to post, comment, or message. '
          'Termination: permanent removal of your account and associated data.\n\n'
          'Severity and repeat violations||'
          'Enforcement depends on the severity of the violation and your history. Serious violations '
          '(e.g. child exploitation, terrorism, hate speech, non-consensual intimate imagery) may '
          'result in immediate termination without warning.\n\n'
          'Appeals||'
          'You can appeal a suspension or termination through our Reporting & Appeals process. '
          'If your appeal is successful, your account and content will be restored.\n\n'
          'Deleting your own account||'
          'You may delete your account at any time through Settings → Account → Delete Account. '
          'See our Data Deletion Policy for what happens to your data.',
    },
    'reporting-appeals-policy': {
      'title': 'Reporting & Appeals Policy',
      'subtitle': 'Reporting abuse and appealing decisions.',
      'sections':
          'How to report||'
          'You can report content, comments, chirps, reels, stories, or accounts that you believe '
          'violate our rules. Use the Report option on the content or profile, or contact our support '
          'team. Reports are reviewed by our moderation team.\n\n'
          'What happens after a report||'
          'We review each report against our Community Guidelines and Content Policy. If we find a '
          'violation, we take enforcement action appropriate to the severity. You will be notified of '
          'the outcome where possible.\n\n'
          'False reports||'
          'Do not submit false or malicious reports. Repeated abuse of the reporting system may '
          'result in action against your account.\n\n'
          'How to appeal||'
          'If your content was removed or your account was restricted or suspended, you can appeal '
          'the decision. Submit an appeal through Settings → Account → Appeals, or reply to the '
          'enforcement notification you received. Include your username and a clear explanation of '
          'why you believe the decision was incorrect.\n\n'
          'Appeal review||'
          'Appeals are reviewed by a different team member than the one who made the original '
          'decision. We aim to respond to appeals within a reasonable timeframe. If successful, '
          'content is restored or the account reinstated.',
    },
    'data-deletion-policy': {
      'title': 'Data Deletion Policy',
      'subtitle': 'Account deletion and personal-data removal.',
      'sections':
          'Deleting your account||'
          'You can delete your Sparrow account at any time via Settings → Account → Delete Account. '
          'Account deletion is permanent and cannot be undone.\n\n'
          'What is deleted||'
          'When you delete your account, we remove your profile, chirps, reels, stories, comments, '
          'likes (flutters), follows, direct messages, and saved content from our public servers. '
          'Your username may become available for others to use.\n\n'
          'Retention||'
          'Some information may be retained for limited periods to comply with legal obligations, '
          'prevent fraud, resolve disputes, or enforce our policies. This includes billing records, '
          'security logs, and reports involving your account. Retained data is stored securely and '
          'not used to identify you publicly.\n\n'
          'Third-party data||'
          'Content others have shared about you (e.g. comments on your posts, photos you appear in) '
          'is not deleted when you delete your account, as it belongs to the users who posted it. '
          'You may request removal of specific content through our reporting process.\n\n'
          'Requests||'
          'To request deletion of your personal data outside of account deletion, contact our '
          'privacy team. We will respond within the timeframe required by applicable data protection '
          'law.',
    },
    'safety-policy': {
      'title': 'Safety Policy',
      'subtitle': 'Harassment, impersonation, threats and harmful content.',
      'sections':
          'Harassment and bullying||'
          'Do not harass, bully, or intimidate other users. This includes repeated unwanted contact, '
          'threats, doxxing (sharing private personal information), encouraging others to harass '
          'someone, or targeting individuals with abusive content.\n\n'
          'Impersonation||'
          'Do not pretend to be someone else. This includes fake accounts impersonating real people, '
          'brands, or public figures, and misleading parody or fan accounts that do not clearly '
          'identify themselves as such.\n\n'
          'Threats and violence||'
          'Threats of violence, calls for self-harm, glorification of violence, or content that '
          'encourages harmful or dangerous acts are strictly prohibited. We may report credible '
          'threats to law enforcement.\n\n'
          'Harmful content||'
          'Content that promotes eating disorders, self-harm, suicide, or dangerous challenges is '
          'not allowed. We may show support resources alongside content that raises concern.\n\n'
          'Hate speech||'
          'Attacks on people based on protected characteristics — including race, ethnicity, '
          'national origin, religion, caste, sex, gender, gender identity, sexual orientation, age, '
          'disability, or serious disease — are prohibited. This includes slurs, dehumanising '
          'language, and calls for exclusion or segregation.\n\n'
          'Keeping Sparrow safe||'
          'We use automated systems and human review to detect and remove harmful content. You can '
          'help by reporting violations and using our safety tools, including Hidden Words, Comment '
          'Filters, blocking, and restricting accounts.',
    },
  };}
