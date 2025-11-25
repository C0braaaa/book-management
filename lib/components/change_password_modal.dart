import 'package:flutter/material.dart';
import '../utils/validator.dart';
import 'app_theme.dart';
import 'app_elevated_button.dart';
import 'app_text_field_password.dart';

class ChangePasswordModal extends StatefulWidget {
  final String oldPassword;
  final Future<void> Function(String newPassword) onChange;

  const ChangePasswordModal({
    super.key,
    required this.oldPassword,
    required this.onChange,
  });

  @override
  State<ChangePasswordModal> createState() => _ChangePasswordModalState();
}

class _ChangePasswordModalState extends State<ChangePasswordModal> {
  final _formKey = GlobalKey<FormState>();
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  bool _isLoading = false;
  String? _oldPassError;

  @override
  void dispose() {
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

 Future<void> _submit() async {
    setState(() {
      _oldPassError = null;
    });
    if (_formKey.currentState!.validate()) {
      if (_oldPassController.text != widget.oldPassword) {
        setState(() {
          _oldPassError = 'Old password is incorrect';
        });
        return;
      }
      setState(() {
        _isLoading = true;
      });
      await widget.onChange(_newPassController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
          maxWidth: 400,
        ),
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withAlpha(51)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const Text(
                  'Change Password',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                AppTextFieldPassword(
                  controller: _oldPassController,
                  labelText: 'Old Password',
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter old password';
                    if (_oldPassError != null) return _oldPassError;
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                AppTextFieldPassword(
                  controller: _newPassController,
                  labelText: 'New Password',
                  validator: Validator.password,
                ),
                const SizedBox(height: 12),
                AppTextFieldPassword(
                  controller: _confirmPassController,
                  labelText: 'Confirm New Password',
                  validator: (value) {
                    final validator = Validator.confirmPassword(_newPassController.text);
                    return validator != null ? validator(value) : null;
                  },
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AppElevatedButton(
                          text: _isLoading ? '' : 'Change',
                          onPressed: _isLoading ? null : _submit,
                          borderRadius: const BorderRadius.all(Radius.circular(20)),
                          height: 38,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF6EE7B7),
                              const Color(0xFF3B82F6),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderColor: Colors.white,
                        ),
                        if (_isLoading)
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}