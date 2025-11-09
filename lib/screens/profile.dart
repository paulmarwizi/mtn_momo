import 'package:flutter/material.dart';
import 'package:momoapp/components/buttons/elevated_button_icon.dart';
import 'package:momoapp/components/circle_avatar.dart';
import 'package:momoapp/components/sliver_app_bar.dart';
import 'package:momoapp/utils/app_strings.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CustomSliverAppBar(
            pinned: true,
            floating: false,
            title: AppStrings.myAccount,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            action: [
              CustomCircleAvatar(child: Icon(Icons.notification_add_outlined)),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  Column(
                    children: [
                      // CustomCircleAvatar(
                      //   radius: 100,
                      //   backgroundImage: AssetImage('assets/images/Osita.jpg'),
                      // ),
                      const CircleAvatar(
                        radius: 100,
                        backgroundImage: AssetImage('assets/images/Osita.jpg'),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Paul T Marwizi",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "+27 71 234 5678",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        "R 2,500.75",
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        AppStrings.currentBalance,
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppStrings.quickActions,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 140,
                          child: CustomElevatedButtonIcon(
                            label: AppStrings.sendMoney,
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).pushNamed(AppStrings.sendMoneyScreenRoute);
                            },
                            icon: Icons.send,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 140,
                          child: CustomElevatedButtonIcon(
                            label: AppStrings.transactionHistory,
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).pushNamed(AppStrings.transactionTwoScreenRoute);
                            },
                            icon: Icons.history_rounded,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // 🔹 Settings List (SliverList)
          SliverList(
            delegate: SliverChildListDelegate([
              _buildListTile(
                icon: Icons.notifications_none,
                title: AppStrings.notifications,
                onTap: () {
                  
                },
              ),
              _buildListTile(
                icon: Icons.settings_outlined,
                title: AppStrings.settings,
                onTap: () {Navigator.of(context).pushNamed(AppStrings.settingsScreenRoute);},
              ),
              _buildListTile(
                icon: Icons.help_outline,
                title: AppStrings.supportAndHelp,
                onTap: () {},
              ),
              const SizedBox(height: 80),
            ]),
          ),
        ],
      ),
    );
  }

  static Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
