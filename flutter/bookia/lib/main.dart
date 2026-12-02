import 'package:bookia/app.dart';
import 'package:bookia/core/di/service_locator.dart';
import 'package:bookia/core/services/dio/dio_provider.dart';
import 'package:bookia/core/services/local/shared_pref.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DioProvider.init();
  await SharedPref.init();
  setupServiceLocator();
  runApp(const MainApp());
}

// Handle Api Failures (dartZ)
// Clean Architecture (data, domain(Optional), presentation)
// Dependency Injection (GetIt)
