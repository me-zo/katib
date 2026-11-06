import 'package:flutter/material.dart';
import 'package:katib/data/database/app_database.dart';

import 'contract/presentation/screens/contract_detail_page.dart';
import 'contract/presentation/screens/contract_form_page.dart';
import 'contract/presentation/screens/contract_list_page.dart';
import 'home/presentation/screens/home_page.dart';
import 'home/presentation/screens/splash.dart';
import 'settings/presentation/screens/settings_page.dart';

class RouteGenerator {
  Route? call(RouteSettings routeSettings) {
    return MaterialPageRoute<void>(
      settings: routeSettings,
      builder: (BuildContext context) => switch (routeSettings.name) {
        HomePage.routeName => const HomePage(),
        ContractListPage.routeName => const ContractListPage(),
        SettingsPage.routeName => const SettingsPage(),
        //todo fix this to be normal and not use arguments
        ContractDetailPage.routeName => ContractDetailPage(
            contract: routeSettings.arguments as Contract,
          ),
        ContractFormPage.routeName => ContractFormPage(
            contract: routeSettings.arguments as Contract?,
          ),
        _ => const Splash(),
      },
    );
  }
}
