import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../core/dependency_registrar/dependencies.dart';
import '../data/shared_preferences/settings_notifier.dart';
import '../features/contacts/presentation/contacts_provider.dart';
import '../features/contract/presentation/contract_provider.dart';
import '../features/home/presentation/home_provider.dart';
import '../features/home/presentation/screens/splash.dart';
import '../features/payments/presentation/payments_provider.dart';
import '../features/route_generator.dart';
import 'localization/resources.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsNotifier>(
          create: (_) => sl<SettingsNotifier>(),
        ),
        ChangeNotifierProvider<HomeProvider>(create: (_) => sl<HomeProvider>()),
        ChangeNotifierProvider<ContractProvider>(
          create: (_) => sl<ContractProvider>(),
        ),
        ChangeNotifierProvider<ContactsProvider>(
          create: (_) => sl<ContactsProvider>(),
        ),
        ChangeNotifierProvider<PaymentsProvider>(
          create: (_) => sl<PaymentsProvider>(),
        ),
      ],
      child: Consumer<SettingsNotifier>(
        builder: (context, settings, child) {
          return MaterialApp(
            builder: (context, widget) => GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: ResponsiveBreakpoints.builder(
                child: widget!,
                breakpoints: const [
                  Breakpoint(start: 0, end: 450, name: MOBILE),
                  Breakpoint(start: 451, end: 800, name: TABLET),
                  Breakpoint(start: 801, end: double.infinity, name: DESKTOP),
                ],
              ),
            ),
            debugShowCheckedModeBanner: false,
            restorationScopeId: 'app',
            localizationsDelegates: [
              Resources.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('ar')],
            localeResolutionCallback: (locale, supportedLocales) {
              for (var supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale!.languageCode) {
                  return supportedLocale;
                }
              }
              return supportedLocales.first;
            },
            locale: settings.getLocale,
            theme: settings.getTheme,
            darkTheme: settings.getTheme,
            onGenerateRoute: RouteGenerator.generateRoute,
            home: const Splash(),
          );
        },
      ),
    );
  }
}
