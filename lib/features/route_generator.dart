import 'package:katib/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

import 'contacts/presentation/screens/contacts_page.dart';
import 'contract/presentation/screens/contract_detail_page.dart';
import 'contract/presentation/screens/contract_form_page.dart';
import 'contract/presentation/screens/contract_list_page.dart';
import 'contract/presentation/screens/contract_parties_page.dart';
import 'payments/presentation/screens/payment_form_page.dart';
import 'payments/presentation/screens/payments_history_page.dart';
import 'home/presentation/screens/home_page.dart';
import 'home/presentation/screens/splash.dart';
import 'settings/presentation/settings_page.dart';

class RouteGenerator {
  Route? call(RouteSettings routeSettings) {
    return MaterialPageRoute<dynamic>(
      settings: routeSettings,
      builder: (BuildContext context) => switch (routeSettings.name) {
        HomePage.routeName => const HomePage(),
        ContractListPage.routeName => const ContractListPage(),
        PaymentsHistoryPage.routeName => const PaymentsHistoryPage(),
        PaymentFormPage.routeName => PaymentFormPage(
            contract: (routeSettings.arguments as PaymentFormArguments).contract,
            remainingBalance:
                (routeSettings.arguments as PaymentFormArguments).remainingBalance,
          ),
        ContactsPage.routeName => ContactsPage(
            selectionMode: routeSettings.arguments == true,
          ),
        SettingsPage.routeName => const SettingsPage(),
        ContractPartiesPage.routeName => ContractPartiesPage(
            contractId: routeSettings.arguments as int,
          ),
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
