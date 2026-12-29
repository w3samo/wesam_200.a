import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Map<String, String>? _localizedStrings;

  Future<bool> load() async {
    try {
      final jsonString = await rootBundle.loadString(
        'lib/l10n/intl_${locale.languageCode}.arb',
      );

      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      _localizedStrings = _flattenMap(jsonMap);
      return true;
    } catch (e) {
      try {
        final jsonString = await rootBundle.loadString(
          'lib/l10n/intl_ar.arb',
        );
        final Map<String, dynamic> jsonMap = json.decode(jsonString);
        _localizedStrings = _flattenMap(jsonMap);
        return true;
      } catch (e) {
        _localizedStrings = {};
        return false;
      }
    }
  }

  // âœ… طھط¹ط¯ظٹظ„ ظ‡ط°ظ‡ ط§ظ„ط¯ط§ظ„ط© ظ„ط­ظ„ ظ…ط´ظƒظ„ط© Map
  Map<String, String> _flattenMap(Map<String, dynamic> map,
      [String prefix = '']) {
    final result = <String, String>{};

    map.forEach((key, value) {
      if (key.startsWith('@')) return;
      final fullKey = prefix.isEmpty ? key : '$prefix.$key';

      if (value is Map) {
        final Map<String, dynamic> castedMap = Map<String, dynamic>.from(value);
        result.addAll(_flattenMap(castedMap, fullKey));
      } else if (value is String) {
        result[fullKey] = value;
      }
    });
    return result;
  }

  String translate(String key, {List<String>? args}) {
    // âœ… ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† null
    if (_localizedStrings == null) {
      return key;
    }

    // âœ… ط§ظ„طھط­ظ‚ظ‚ ظ…ظ† ظˆط¬ظˆط¯ ط§ظ„ظ…ظپطھط§ط­
    final translation = _localizedStrings![key];

    if (translation == null) {
      if (locale.languageCode == 'ar') {
        const arFallback = <String, String>{
          'tender.draft': 'مسودة',
          'dashboard.completedTenders': 'المناقصات المكتملة',
          'tender.status.open': 'مفتوحة',
        };
        final fallback = arFallback[key];
        if (fallback != null) return fallback;
      }
      return key;
    }

    // âœ… ط§ظ„ط¢ظ† translation ط؛ظٹط± nullable
    String result = translation;

    if (args != null && args.isNotEmpty) {
      for (int i = 0; i < args.length; i++) {
        result = result.replaceAll('{$i}', args[i]);
        result = result.replaceAll('{${i + 1}}', args[i]);
        result = result.replaceAll('{arg${i + 1}}', args[i]);
      }
    }

    return result;
  }

  bool get isRTL {
    return locale.languageCode == 'ar';
  }

  TextDirection get textDirection {
    return isRTL ? TextDirection.rtl : TextDirection.ltr;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
