import 'package:flutter/widgets.dart';

ImageProvider? resolveAvatarImageProviderImpl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('blob:') ||
      path.startsWith('data:') ||
      path.startsWith('http://') ||
      path.startsWith('https://')) {
    return NetworkImage(path);
  }
  return null;
}
