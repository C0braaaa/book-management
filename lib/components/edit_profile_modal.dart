import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import 'app_theme.dart';
import 'app_elevated_button.dart';
import 'app_text_field.dart';
import 'image_picker_field.dart';

class EditProfileModal extends StatefulWidget {
  final UserModel user;
  final Future<void> Function(UserModel) onSave;

  const EditProfileModal({
    super.key,
    required this.user,
    required this.onSave,
  });

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _usernameController;
  late TextEditingController _roleController;
  late TextEditingController _imageStrController;
  late TextEditingController _phoneNumberController;
  late TextEditingController _ageController;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.user.email);
    _usernameController = TextEditingController(text: widget.user.username);
    _roleController = TextEditingController(text: widget.user.role);
    _imageStrController = TextEditingController(text: widget.user.imageStr ?? '');
    _phoneNumberController = TextEditingController(text: widget.user.phoneNumber ?? '');
    _ageController = TextEditingController(text: widget.user.age ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _roleController.dispose();
    _imageStrController.dispose();
    _phoneNumberController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _imageStrController.text = pickedFile.path;
      setState(() {});
    }
  }

  void _clearImage() {
    _imageStrController.clear();
    setState(() {});
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final updatedUser = UserModel(
        email: _emailController.text,
        username: _usernameController.text,
        password: widget.user.password, // Không thay đổi password
        role: _roleController.text,
        imageStr: _imageStrController.text,
        phoneNumber: _phoneNumberController.text,
        age: _ageController.text,
      );
      await widget.onSave(updatedUser);
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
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
                  'Edit Profile',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _emailController,
                  labelText: 'Email',
                  validator: (v) => v == null || v.isEmpty ? 'Enter email' : null,
                  enabled: false, // Không cho sửa email
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _usernameController,
                  labelText: 'Username',
                  validator: (v) => v == null || v.isEmpty ? 'Enter username' : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _roleController,
                  labelText: 'Role',
                  validator: (v) => v == null || v.isEmpty ? 'Enter role' : null,
                  enabled: false, // Không cho sửa role
                ),
                const SizedBox(height: 12),
                ImagePickerField(
                  controller: _imageStrController,
                  label: 'Photo',
                  enabled: true,
                  onPick: _pickImage,
                  onClear: _clearImage,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _phoneNumberController,
                  labelText: 'Phone Number',
                  validator: null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _ageController,
                  labelText: 'Age',
                  keyboardType: TextInputType.number,
                  validator: null,
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 200,
                    child: AppElevatedButton(
                      text: 'Save',
                      onPressed: _submit,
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