import 'dart:io';
import 'package:flutter/widgets.dart';

export 'dart:io' show File;

Widget buildFileImage(
  String path, {
  BoxFit? fit,
  Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
}) {
  return Image.file(
    File(path),
    fit: fit,
    errorBuilder: errorBuilder,
  );
}
