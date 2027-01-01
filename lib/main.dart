import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/dependency_registrar/dependencies.dart';
import 'core/helpers/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Log.initLogger(types: [LogType.all]);

  await Future.wait([Dependencies.init()]);

  runApp(const MyApp());
}
