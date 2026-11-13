import 'package:get/get.dart';

import '../bindings/page_bindings.dart';
import '../views/login_view.dart';
import '../views/movie_detail_view.dart';
import '../views/shell_view.dart';
import '../views/write_review_view.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const home = '/home';
  static const movie = '/movie';
  static const writeReview = '/write-review';

  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(name: home, page: () => const ShellView(), binding: ShellBinding()),
    GetPage(name: movie, page: () => const MovieDetailView()),
    GetPage(
      name: writeReview,
      page: () => const WriteReviewView(),
      binding: ReviewFormBinding(),
    ),
  ];
}
