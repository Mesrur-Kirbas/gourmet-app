import 'package:flutter/widgets.dart';
import 'package:flutter_gourmet_app/app/app.dart';
import 'package:flutter_gourmet_app/core/database/database_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDatabasePlatform();
  runApp(const GourmetApp());
}
