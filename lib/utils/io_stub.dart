// Stub for web — dart:io types not available on web.
// These stubs are never actually called on web; they just prevent
// the import from crashing the web build.

class Platform {
  static String get operatingSystem => 'web';
  static String get operatingSystemVersion => '';
  static String get version => '0.0.0';
  static bool get isIOS => false;
  static bool get isAndroid => false;
}

class File {
  final String path;
  File(this.path);
  bool existsSync() => false;
}

enum InternetAddressType { IPv4, IPv6, unix, any }

class InternetAddress {
  final String address;
  final bool isLoopback;
  InternetAddress(this.address, {this.isLoopback = false});
}

class NetworkInterface {
  final String name;
  final List<InternetAddress> addresses;
  NetworkInterface(this.name, this.addresses);
  static Future<List<NetworkInterface>> list({
    InternetAddressType? type,
    bool includeLinkLocal = false,
  }) async =>
      [];
}

class SocketException implements Exception {
  final String message;
  const SocketException(this.message);
  @override
  String toString() => 'SocketException: $message';
}
