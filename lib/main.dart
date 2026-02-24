import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/app_pages.dart';
import 'app/app_routes.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const EmiApp());
}

class EmiApp extends StatelessWidget {
  const EmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart EMI',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      initialRoute: AppRoutes.main,
      getPages: AppPages.pages,
    );
  }
}