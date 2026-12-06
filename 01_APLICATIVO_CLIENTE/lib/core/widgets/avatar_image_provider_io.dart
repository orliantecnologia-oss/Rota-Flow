import 'dart:io';

import 'package:flutter/widgets.dart';

ImageProvider? resolveAvatarImageProviderImpl(String? path) {
  if (path == null || path.isEmpty) return null;
  final file = File(path);
  if (!file.existsSync()) return null;
  return FileImage(file);
}
