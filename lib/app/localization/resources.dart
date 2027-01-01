import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class Resources {
  final Locale locale;
  static const _supportedLanguages = ['en', 'ar'];
  late Map<String, dynamic> _localizedStrings;

  Resources(this.locale);

  static Resources? of(BuildContext context) {
    return Localizations.of<Resources>(context, Resources);
  }

  Future<bool> load() async {
    String jsonString = await rootBundle.loadString(
      'lib/app/localization/resources/${locale.languageCode}.json',
    );
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  String translate(String key) {
    return (_localizedStrings[key] ?? key).toString();
  }

  static const LocalizationsDelegate<Resources> delegate = _ResourcesDelegate();
}

class _ResourcesDelegate extends LocalizationsDelegate<Resources> {
  const _ResourcesDelegate();

  @override
  bool isSupported(Locale locale) =>
      Resources._supportedLanguages.contains(locale.languageCode);

  @override
  Future<Resources> load(Locale locale) async {
    Resources localizations = Resources(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_ResourcesDelegate old) => false;
}
