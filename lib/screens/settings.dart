import 'package:flutter/material.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/utils/app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _onTapItem(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title tapped'),
        duration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const horizontalPadding = 20.0;
    return Scaffold(
      appBar: Toolbar(
        title: AppStrings.settings,
        elevation: 10,
        backgroundColor: Colors.transparent,
        leading: const SizedBox.shrink(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 28),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),

                // Account Management section
                const SectionTitle(title: AppStrings.accountManagement),
                const SizedBox(height: 8),
                SectionCard(
                  children: [
                    SettingsRow(
                      icon: Icons.person_outline,
                      label: AppStrings.updateProfile,
                      onTap: () {
                        Navigator.of(
                          context,
                        ).pushNamed(AppStrings.editScreenRoute);
                      },
                    ),
                    SettingsRow(
                      icon: Icons.vpn_key_outlined,
                      label: AppStrings.changePin,
                      onTap: () => _onTapItem(context, 'Change PIN'),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Security Settings
                const SectionTitle(title: AppStrings.securitySettings),
                const SizedBox(height: 8),
                SectionCard(
                  children: [
                    SettingsRow(
                      icon: Icons.lock_outline,
                      label: AppStrings.logInPreferences,
                      onTap: () => _onTapItem(context, 'Login Preferences'),
                    ),
                    SettingsRow(
                      icon: Icons.shield_outlined,
                      label: AppStrings.twoFactorAuth,
                      onTap: () =>
                          _onTapItem(context, 'Two-Factor Authentication'),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // App Preferences
                const SectionTitle(title: AppStrings.appPreferences),
                const SizedBox(height: 8),
                SectionCard(
                  children: [
                    SettingsRow(
                      icon: Icons.notifications_none_outlined,
                      label: AppStrings.notificationSettings,
                      onTap: () => _onTapItem(context, 'Notification Settings'),
                    ),
                    SettingsRow(
                      icon: Icons.palette_outlined,
                      label: AppStrings.themeHeadingText,
                      onTap: () => _onTapItem(context, 'Theme'),
                    ),
                    SettingsRow(
                      icon: Icons.language,
                      label: AppStrings.language,
                      onTap: () => _onTapItem(context, 'Language'),
                    ),
                    SettingsRow(
                      icon: Icons.description_outlined,
                      label: AppStrings.privacyPolicy,
                      onTap: () => _onTapItem(context, 'Privacy Policy'),
                      showDivider: false,
                    ),
                  ],
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable title for sections (large bold text)
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Colors.black87,
      ),
    );
  }
}

/// Card-like container used for grouped settings rows
class SectionCard extends StatelessWidget {
  final List<Widget> children;
  const SectionCard({required this.children, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

/// Single row used inside cards: icon, label, trailing chevron, optional divider
class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  const SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDivider = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Row height and paddings chosen to match screenshot spacing
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          splashColor: Colors.grey.withOpacity(0.12),
          highlightColor: Colors.transparent,
          child: SizedBox(
            height: 66,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 20, color: Colors.black54),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.black26),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            indent: 12,
            endIndent: 12,
            color: Color(0xFFF0F0F0),
          ),
      ],
    );
  }
}
