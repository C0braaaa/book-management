import 'package:flutter/material.dart';
import 'app_theme.dart';

class CustomDrawer extends StatelessWidget {
  final bool isAdmin;
  final Future<void> Function(bool)? onManageBookSelected;
  final bool isManageBookSelected;
  final Future<void> Function(bool)? onManageUserSelected;
  final bool isManageUserSelected;
  final Future<void> Function(bool)? onManageBookContentSelected;
  final bool isManageBookContentSelected;
  final Future<void> Function(bool)? onActivitySelected;
  final bool isActivitySelected;

  const CustomDrawer({
    super.key,
    this.isAdmin = false,
    this.onManageBookSelected,
    this.isManageBookSelected = false,
    this.onManageUserSelected,
    this.isManageUserSelected = false,
    this.onManageBookContentSelected,
    this.isManageBookContentSelected = false,
    this.onActivitySelected,
    this.isActivitySelected = false,
  });

  Future<void> _closeDrawer(BuildContext context) async {
    await Future.delayed(const Duration(seconds: 1));
    if (Navigator.of(context).canPop()) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.dashboard_rounded,
                    color: Colors.white,
                    size: 50,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dashboard',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ),
          if (onManageBookSelected != null)
            Column(
              children: [
                ListTile(
                  selected: isManageBookSelected,
                  selectedTileColor: AppColors.primary.withAlpha(20),
                  leading: isAdmin
                      ? const Icon(Icons.book) // Admin: icon book
                      : const Icon(Icons.home), // User: icon home
                  title: Text(
                    isAdmin ? 'Manage Books' : 'Home', // Admin: Manage Books, User: Home
                  ),
                  onTap: () async {
                    await onManageBookSelected!(true);
                    await _closeDrawer(context);
                  },
                ),
                if (!isAdmin) const Divider(),
              ],
            ),
          if (isAdmin && onManageUserSelected != null) ...[
            const Divider(),
            ListTile(
              selected: isManageUserSelected,
              selectedTileColor: AppColors.primary.withAlpha(20),
              leading: const Icon(Icons.people),
              title: const Text('Manage Users'),
              onTap: () async {
                await onManageUserSelected!(true);
                await _closeDrawer(context);
              },
            ),
            if (onManageBookContentSelected != null)
              ListTile(
                selected: isManageBookContentSelected,
                selectedTileColor: AppColors.primary.withAlpha(20),
                leading: const Icon(Icons.description),
                title: const Text('Manage Book Content'),
                onTap: () async {
                  await onManageBookContentSelected!(true);
                  await _closeDrawer(context);
                },
              ),
          ],
          if (onActivitySelected != null)
            ListTile(
              selected: isActivitySelected,
              selectedTileColor: AppColors.primary.withAlpha(20),
              leading: const Icon(Icons.bar_chart),
              title: const Text('Activity'),
              onTap: () async {
                await onActivitySelected!(true);
                await _closeDrawer(context);
              },
            ),
        ],
      ),
    );
  }
}