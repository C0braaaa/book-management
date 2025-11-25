import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../utils/constants.dart';
import '../utils/shared_prefs.dart';
import '../components/app_theme.dart';
import '../components/app_elevated_button.dart';
import 'login_page.dart';
import 'register_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  bool _isLastPage = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onGetStarted() async {
    // Kiểm tra trạng thái đăng nhập trước
    final email = await SharedPrefs.getLoggedInEmail();
    if (email != null) {
      // Nếu đã đăng nhập, kiểm tra role để chuyển đến trang tương ứng
      final user = await SharedPrefs.findUserByEmail(email);
      if (user != null && mounted) {
        if (user.role == 'admin') {
          Navigator.pushReplacementNamed(context, '/admin', arguments: email);
        } else {
          Navigator.pushReplacementNamed(context, '/home', arguments: email);
        }
        return;
      }
    }

    // Nếu chưa đăng nhập, kiểm tra xem có phải lần đầu không
    final isFirstTime = await SharedPrefs.isFirstTime();
    if (!mounted) return;

    if (isFirstTime) {
      // Nếu là lần đầu, chuyển đến trang register
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const RegisterPage()),
      );
    } else {
      // Nếu không phải lần đầu, chuyển đến trang login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _isLastPage = index == 2;
                });
              },
              children: const [
                OnboardingContent(
                  image: 'assets/images/onboarding1.jpg',
                  title: AppStrings.onboardingTitle1,
                  description: AppStrings.onboardingDesc1,
                ),
                OnboardingContent(
                  image: 'assets/images/onboarding2.jpg',
                  title: AppStrings.onboardingTitle2,
                  description: AppStrings.onboardingDesc2,
                ),
                OnboardingContent(
                  image: 'assets/images/onboarding3.jpg',
                  title: AppStrings.onboardingTitle3,
                  description: AppStrings.onboardingDesc3,
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 80,
              child: Column(
                children: [
                  Center(
                    child: AnimatedSmoothIndicator(
                      activeIndex: _pageController.hasClients 
                          ? (_pageController.page?.round() ?? 0)
                          : 0,
                      count: 3,
                      effect: WormEffect(
                        dotColor: AppColors.hint.withAlpha(128),
                        activeDotColor: AppColors.textPrimary,
                        dotHeight: 10,
                        dotWidth: 10,
                        spacing: 16,
                      ),
                    ),
                  ),
                  if (_isLastPage) ...[
                    const SizedBox(height: 32),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 200,
                        ),
                        child: AppElevatedButton.gradientOutline(
                          onPressed: _onGetStarted,
                          text: AppStrings.getStarted,
                          height: 56,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingContent extends StatelessWidget {
  final String image;
  final String title;
  final String description;

  const OnboardingContent({
    super.key,
    required this.image,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 64, 32, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            image,
            height: 300,
          ),
          const SizedBox(height: 32),
          Text(
            title,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}