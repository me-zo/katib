import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../core/dependency_registrar/dependencies.dart';
import '../data/shared_preferences/settings_notifier.dart';
import '../features/contract/presentation/manager/contract_provider.dart';
import '../features/home/presentation/manager/home_provider.dart';
import '../features/home/presentation/screens/splash.dart';
import '../features/route_generator.dart';
import 'localization/resources.dart';

class MyApp extends StatefulWidget {
  const MyApp({
    Key? key,
  }) : super(key: key);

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
        ChangeNotifierProvider<HomeProvider>(
          create: (_) => sl<HomeProvider>(),
        ),
        ChangeNotifierProvider<ContractProvider>(
          //todo this is not good to load contracts here, we should load them in the home page and not the app
          create: (_) => sl<ContractProvider>()..loadContracts(),
        ),
      ],
      child: Consumer<SettingsNotifier>(
        builder: (context, settings, child) {
          return MaterialApp(
            builder: (context, widget) => ResponsiveBreakpoints.builder(
              child: widget!,
              breakpoints: const [
                Breakpoint(start: 0, end: 450, name: MOBILE),
                Breakpoint(start: 451, end: 800, name: TABLET),
                Breakpoint(start: 801, end: double.infinity, name: DESKTOP),
              ],
            ),
            debugShowCheckedModeBanner: false,
            restorationScopeId: 'app',
            localizationsDelegates: const [
              Resources.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale("en"),
              Locale("ar"),
            ],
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
            onGenerateRoute: RouteGenerator().call,
            home: const Splash(),
          );
        },
      ),
    );
  }
}