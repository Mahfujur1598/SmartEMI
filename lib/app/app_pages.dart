import 'package:get/get.dart';
import '../controllers/emi_controller.dart';
import '../views/main_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      binding: BindingsBuilder(() {
        Get.put(EmiController(), permanent: true);
      }),
    ),
  ];
}