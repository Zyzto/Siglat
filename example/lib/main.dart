import 'package:flutter/material.dart';

import 'app.dart';
import 'catalog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await bootExampleLogging();
  runApp(const ExampleApp());
}
