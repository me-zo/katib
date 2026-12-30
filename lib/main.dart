import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/dependency_registrar/dependencies.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Dependencies.init();
  runApp(const MyApp());
}
