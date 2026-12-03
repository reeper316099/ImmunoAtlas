/// Hands an allowed link to the operating system. The app itself makes no request.
library;

import 'package:url_launcher/url_launcher.dart';

import '../domain/links.dart';

/// Opens [url] in the system browser; returns false if it is not allowed or could not be opened.
Future<bool> openExternalLink(String url) async {
  if (!isAllowedLink(url)) return false;
  try {
    return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}
