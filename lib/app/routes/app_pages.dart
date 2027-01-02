import 'package:get/get.dart';

import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/faq_page.dart';
import '../../features/profile/presentation/bindings/profile_binding.dart';
import '../../features/home/presentation/bindings/home_binding.dart';
import '../../features/splash/presentation/pages/splash_page.dart';

abstract class Routes {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const faq = '/faq';
  static const onboarding = '/onboarding';
}

final appPages = [
  GetPage(name: Routes.splash, page: () => const SplashPage()),
  GetPage(name: Routes.login, page: () => const AuthPage()),
  GetPage(
    name: Routes.home,
    page: () => const HomePage(),
    bindings: [ProfileBinding(), HomeBinding()],
  ),
  GetPage(name: Routes.faq, page: () => const FaqPage()),
  GetPage(name: Routes.onboarding, page: () => const OnboardingPage()),
];
