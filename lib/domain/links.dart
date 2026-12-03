/// Which web addresses the app may hand to the system browser.
library;

/// Hosts used by our sources and licenses.
const Set<String> allowedHosts = {'europepmc.org', 'creativecommons.org', 'github.com'};

/// True only for https links to a listed host, without embedded user names or odd ports.
bool isAllowedLink(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      uri.scheme == 'https' &&
      allowedHosts.contains(uri.host) &&
      uri.userInfo.isEmpty &&
      uri.port == 443;
}
