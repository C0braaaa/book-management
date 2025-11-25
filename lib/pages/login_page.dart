import 'package:flutter/material.dart';
import '../components/app_elevated_button.dart';
import '../components/app_text_field.dart';
import '../components/app_text_field_password.dart';
import '../components/app_theme.dart';
import '../components/custom_toast.dart';
import '../services/auth_service.dart';
import '../utils/validator.dart';
import '../utils/constants.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _toastShown = false;

  @override
  void initState() {
    super.initState();
    _emailController.text = '';
    _toastShown = false; // Reset lại mỗi lần LoginPage được tạo
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.isNotEmpty && !_toastShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomToast.showSuccess(context, args);
      });
      _toastShown = true;
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await AuthService.login(
        context,
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (mounted) {
        CustomToast.showSuccess(context, 'Login successful');
      }
    } catch (e) {
      if (mounted) {
        CustomToast.showError(context, e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 80),
                    // Logo hoặc icon sách
                    const Icon(
                      Icons.menu_book,
                      size: 80,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppStrings.welcomeBack,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.signInToContinue,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    AppTextField(
                      controller: _emailController,
                      prefixIcon: const Icon(Icons.email, color: AppColors.textPrimary),
                      hintText: 'Email',
                      validator: Validator.email,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AppTextFieldPassword(
                      controller: _passwordController,
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.password, color: AppColors.textPrimary),
                      validator: Validator.password,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) {
                        _handleLogin();
                      },
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 200,
                        ),
                        child: AppElevatedButton.gradientOutline(
                          onPressed: _isLoading ? null : _handleLogin,
                          text: AppStrings.signIn,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.dontHaveAccount,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: _navigateToRegister,
                          child: Text(
                            AppStrings.createAccount,
                            style: const TextStyle(
                              color: AppColors.textHref,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}