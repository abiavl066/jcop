import 'package:flutter/widgets.dart';

// Stub for web — File is not available on web.
class File {
  final String path;
  File(this.path);
  bool existsSync() => false;
}

Widget buildFileImage(
  String path, {
  BoxFit? fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  return const SizedBox.shrink();
}
