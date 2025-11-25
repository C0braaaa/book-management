import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/shared_prefs.dart';
import 'app_theme.dart';
import 'gradient_logo_text.dart';
import 'edit_profile_modal.dart';
import 'change_password_modal.dart';
import 'custom_toast.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String email;
  final String title;
  final bool isAdmin;
  final VoidCallback onMenuPressed;
  final List<Widget>? actions;
  final VoidCallback? onProfileUpdated;

  const CustomAppBar({
    super.key,
    required this.email,
    required this.title,
    this.isAdmin = false,
    required this.onMenuPressed,
    this.actions,
    this.onProfileUpdated,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  UserModel? user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userData = await SharedPrefs.findUserByEmail(widget.email);
    if (mounted) {
      setState(() {
        user = userData;
        _isLoading = false;
      });
    }
  }

  void _handleSignOut() async {
    // Xóa trạng thái đăng nhập và trạng thái trang
    await SharedPrefs.setLoggedIn(null);
    
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showProfileDialog() {
    if (user == null) return;
    showDialog(
      context: context,
      builder: (context) => EditProfileModal(
        user: user!,
        onSave: (updatedUser) async {
          final users = await SharedPrefs.getUsers();
          final updatedUsers = users.map((u) => u.email == updatedUser.email ? updatedUser : u).toList();
          await SharedPrefs.saveUsers(updatedUsers);
          await _loadUserData();
          if (widget.onProfileUpdated != null) {
            widget.onProfileUpdated!(); // Gọi callback reload user list
          }
          if (mounted) {
            CustomToast.showSuccess(context, 'Profile updated successfully');
          }
        },
      ),
    );
  }

  void _showChangePasswordDialog() {
    if (user == null) return;
    // Lưu context hiện tại để sử dụng sau
    final currentContext = context;
    
    showDialog(
      context: currentContext,
      builder: (dialogContext) => ChangePasswordModal(
        oldPassword: user?.password ?? '',
        onChange: (newPassword) async {
          if (user == null) return;
          
          final users = await SharedPrefs.getUsers();
          final updatedUser = UserModel(
            username: user!.username,
            email: user!.email,
            password: newPassword,
            role: user!.role,
            imageStr: user!.imageStr,
            age: user!.age,
          );
          final updatedUsers = users.map((u) => u.email == updatedUser.email ? updatedUser : u).toList();
          await SharedPrefs.saveUsers(updatedUsers);

          // Đóng dialog trước
          Navigator.of(dialogContext).pop();

          // Đợi dialog đóng xong
          await Future.delayed(const Duration(milliseconds: 200));

          // Kiểm tra mounted trước khi sử dụng context
          if (!mounted) return;
          
          // Chuyển về trang login
          Navigator.of(currentContext).pushNamedAndRemoveUntil(
            '/login',
            (route) => false,
            arguments: 'Password changed successfully. Please log in again.',
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 1,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppColors.primary),
        onPressed: widget.onMenuPressed,
      ),
      title: GradientLogoText(
        text: widget.isAdmin ? 'Admin Page' : 'Home Page',
      ),
      centerTitle: false,
      actions: [
        if (widget.actions != null) ...widget.actions!,
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: _isLoading
              ? CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                )
              : PopupMenuButton<String>(
                  offset: const Offset(0, 50),
                  icon: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.backgroundGradient,
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            backgroundImage: (user != null && user!.imageStr != null && user!.imageStr!.isNotEmpty)
                                ? (user!.imageStr!.startsWith('http')
                                    ? NetworkImage(user!.imageStr!)
                                    : FileImage(File(user!.imageStr!)) as ImageProvider)
                                : null,
                            child: (user == null || user!.imageStr == null || user!.imageStr!.isEmpty)
                                ? Text(
                                    user?.username.substring(0, 1).toUpperCase() ?? '',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary.withAlpha(25),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_drop_down,
                              size: 14,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'profile',
                      child: Row(
                        children: [
                          Icon(Icons.person_outline, color: AppColors.textBlack),
                          const SizedBox(width: 8),
                          Text(
                            'Manage Profile',
                            style: TextStyle(color: AppColors.textBlack),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'password',
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline, color: AppColors.textBlack),
                          const SizedBox(width: 8),
                          Text(
                            'Change Password',
                            style: TextStyle(color: AppColors.textBlack),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: AppColors.textBlack),
                          const SizedBox(width: 8),
                          Text(
                            'Sign Out',
                            style: TextStyle(color: AppColors.textBlack),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'profile':
                        _showProfileDialog();
                        break;
                      case 'password':
                        _showChangePasswordDialog();
                        break;
                      case 'logout':
                        _handleSignOut();
                        break;
                    }
                  },
                ),
        ),
      ],
    );
  }
}