import 'package:flutter/material.dart';

import 'ecorio_app.dart';
import 'ecorio_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await createDefaultRepository();
  runApp(EcoRioApp(repository: repository));
}
