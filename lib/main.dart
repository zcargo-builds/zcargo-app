import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/api/api_client.dart';
import 'core/auth/session_cubit.dart';
import 'core/di/locator.dart';
import 'core/push/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  await setupLocator();
  PushService.attach(locator<SessionCubit>(), locator<ApiClient>());
  runApp(const ZCargoApp());
}
