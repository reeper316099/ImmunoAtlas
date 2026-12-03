/// Static checks behind the promise that the app makes no network requests.
library;

/// Packages whose purpose is networking.
const Set<String> networkPackages = {
  'http',
  'http2',
  'http_parser',
  'dio',
  'chopper',
  'web_socket',
  'web_socket_channel',
  'socket_io_client',
  'grpc',
  'graphql',
  'firebase_core',
  'sentry',
  'sentry_flutter',
  'connectivity_plus',
  'cached_network_image',
  'google_fonts',
};

final RegExp _networkCode = RegExp(
  r'\b(HttpClient|HttpServer|Socket|RawSocket|SecureSocket|ServerSocket|RawDatagramSocket|WebSocket|NetworkImage|NetworkAssetBundle)\b'
  r'|Image\.network',
);

/// Names every runtime package that is on the networking list.
List<String> findNetworkPackages(Iterable<String> runtimePackages) => [
  for (final name in runtimePackages)
    if (networkPackages.contains(name)) 'runtime dependency "$name" is a networking package',
];

/// Reports lines of app source that use a networking API.
List<String> findNetworkCode(String path, String source) => [
  for (final (i, line) in source.split('\n').indexed)
    if (_networkCode.hasMatch(line)) '$path:${i + 1}: uses a networking API',
];

/// Reports a release entitlements file that grants network access.
List<String> findNetworkEntitlements(String path, String plist) => [
  if (plist.contains('com.apple.security.network.')) '$path: grants a network entitlement',
];
