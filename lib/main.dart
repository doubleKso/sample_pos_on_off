import 'package:app_logger/app_logger.dart';
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/di/injection_container.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Logger.log(message: 'Hello World!!!');
  await di.configureDependencies();
  runApp(const PosApp());
}
