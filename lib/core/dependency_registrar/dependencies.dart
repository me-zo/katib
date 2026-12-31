import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:katib/core/dependency_registrar/feature_dependencies/home_dep.dart';
import 'package:katib/core/dependency_registrar/feature_dependencies/contacts_dep.dart';
import 'package:katib/data/shared_preferences/settings_notifier.dart';
import 'package:katib/data/database/app_database.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'feature_dependencies/contract_dep.dart';
import 'feature_dependencies/payments_dep.dart';

final sl = GetIt.instance;

class Dependencies {
  static Future<void> init() async {
    //#region Common Dependencies

    sl.registerLazySingleton<Connectivity>(() => Connectivity());

    var sharedPreferences = await SharedPreferences.getInstance();
    sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

    sl.registerLazySingleton<SettingsNotifier>(() => SettingsNotifier());

    final database = AppDatabase();
    sl.registerSingleton<AppDatabase>(database);

    //#endregion

    homeDependencies(sl);
    contractDependencies(sl);
    paymentsDependencies(sl);
    contactsDependencies(sl);
  }
}