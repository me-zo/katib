import 'package:katib/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';

import 'contacts/presentation/screens/contacts_page.dart';
import 'contract/presentation/screens/contract_detail_page.dart';
import 'contract/presentation/screens/contract_form_page.dart';
import 'contract/presentation/screens/contract_list_page.dart';
import 'contract/presentation/screens/contract_parties_page.dart';
import 'home/presentation/screens/home_page.dart';
import 'home/presentation/screens/splash.dart';
import 'payments/presentation/screens/payment_form_page.dart';
import 'payments/presentation/screens/payments_history_page.dart';
import 'settings/presentation/settings_page.dart';

class RouteGenerator {
  static Route? generateRoute(RouteSettings routeSettings) {
    return FadePageRoute<dynamic>(
      settings: routeSettings,
      builder:
          _namedRoutesMap[routeSettings.name] ?? (context) => const Splash(),
    );
  }

  static Map<String, WidgetBuilder> get _namedRoutesMap => {
    HomePage.routeName: (context) => const HomePage(),
    ContractListPage.routeName: (context) => const ContractListPage(),
    PaymentsHistoryPage.routeName: (context) => const PaymentsHistoryPage(),
    PaymentFormPage.routeName: (context) => PaymentFormPage(
      contract:
          (ModalRoute.of(context)?.settings.arguments as PaymentFormArguments)
              .contract,
      remainingBalance:
          (ModalRoute.of(context)?.settings.arguments as PaymentFormArguments)
              .remainingBalance,
    ),
    ContactsPage.routeName: (context) => ContactsPage(
      selectionMode: ModalRoute.of(context)?.settings.arguments == true,
    ),
    SettingsPage.routeName: (context) => const SettingsPage(),
    ContractPartiesPage.routeName: (context) => ContractPartiesPage(
      contractId: ModalRoute.of(context)?.settings.arguments as int,
    ),
    ContractDetailPage.routeName: (context) => ContractDetailPage(
      contract: ModalRoute.of(context)?.settings.arguments as Contract,
    ),
    ContractFormPage.routeName: (context) => ContractFormPage(
      contract: ModalRoute.of(context)?.settings.arguments as Contract?,
    ),
  };
}

class FadePageRoute<T> extends PageRoute<T> {
  final WidgetBuilder builder;

  FadePageRoute({required this.builder, super.settings});

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(opacity: animation, child: child);
  }
}
