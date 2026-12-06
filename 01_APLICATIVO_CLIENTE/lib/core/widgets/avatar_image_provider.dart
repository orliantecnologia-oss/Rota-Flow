import 'package:flutter/widgets.dart';

import 'avatar_image_provider_stub.dart'
    if (dart.library.io) 'avatar_image_provider_io.dart'
    if (dart.library.js_interop) 'avatar_image_provider_web.dart' as impl;

/// Resolve um [ImageProvider] compatível tanto com arquivos locais (Android)
/// quanto com URLs `blob:`/`data:`/`http:` no Flutter Web, sem importar `dart:io` na Web.
ImageProvider? resolveAvatarImageProvider(String? path) =>
    impl.resolveAvatarImageProviderImpl(path);
