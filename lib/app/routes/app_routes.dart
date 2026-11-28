import 'package:get/get.dart';

import '../bindings/page_bindings.dart';
import '../views/login_view.dart';
import '../views/password_recovery_view.dart';
import '../views/movie_detail_view.dart';
import '../views/shell_view.dart';
import '../views/write_review_view.dart';
import 'auth_middleware.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const home = '/home';
  static const movie = '/movie';
  static const writeReview = '/write-review';

  static final pages = <GetPage<dynamic>>[
    GetPage(name: forgotPassword, page: () => const PasswordRecoveryView()),
    GetPage(
      name: resetPassword,
      page: () => const PasswordRecoveryView(reset: true),
    ),
    GetPage(
      name: login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: home,
      page: () => const ShellView(),
      binding: ShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: movie,
      page: () => const MovieDetailView(),
      binding: MovieDetailBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: writeReview,
      page: () => const WriteReviewView(),
      binding: ReviewFormBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
