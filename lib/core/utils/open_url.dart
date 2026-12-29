import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openUrl(String url) async {
  final uri = Uri.parse(url);

  final success = await launchUrl(
    uri,
    mode: kIsWeb
        ? LaunchMode.platformDefault // Web: تبويب جديد
        : LaunchMode.externalApplication, // Mobile
  );

  if (!success) {
    throw Exception('فشل فتح الرابط');
  }
}
