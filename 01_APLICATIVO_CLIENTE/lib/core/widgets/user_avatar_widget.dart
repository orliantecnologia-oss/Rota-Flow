import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../providers/app_providers.dart';
import '../theme/app_tokens.dart';
import 'avatar_image_provider.dart';
import 'edge_to_edge_helpers.dart';
import 'l10n_ext.dart';

/// Avatar circular do passageiro exibindo foto real (Câmera/Galeria) ou iniciais.
class UserAvatarWidget extends ConsumerWidget {
  const UserAvatarWidget({
    super.key,
    this.size = 44,
    this.backgroundColor,
    this.foregroundColor,
  });

  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authSessionProvider);
    final avatarPath = ref.watch(avatarPathProvider);
    final tokens = context.tokens;

    final bg = backgroundColor ?? tokens.surface;
    final fg = foregroundColor ?? tokens.inkPrimary;

    final imageProvider = resolveAvatarImageProvider(avatarPath);

    if (imageProvider != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: tokens.hairline, width: 1.5),
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    final initials = _extractInitials(user?.fullName);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: tokens.hairline),
      ),
      child: initials != null
          ? Text(
              initials,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.34,
                  ),
            )
          : Icon(
              LucideIcons.user,
              size: size * 0.46,
              color: fg,
            ),
    );
  }

  String? _extractInitials(String? name) {
    if (name == null || name.trim().isEmpty) return null;
    const particles = <String>{'da', 'de', 'do', 'dos', 'das', 'e', 'y'};
    final rawParts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (rawParts.isEmpty) return null;
    final meaningful = rawParts
        .where((p) => !particles.contains(p.toLowerCase()))
        .toList();
    final parts = meaningful.isNotEmpty ? meaningful : rawParts;
    String firstScalar(String value) =>
        value.runes.isEmpty ? '' : String.fromCharCode(value.runes.first);

    if (parts.length == 1) {
      return firstScalar(parts.first).toUpperCase();
    }
    return '${firstScalar(parts.first)}${firstScalar(parts.last)}'
        .toUpperCase();
  }
}

/// Abre seletor acessível para capturar foto pela Câmera ou escolher da Galeria.
Future<void> showAvatarPhotoPickerSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final picker = ImagePicker();
  final currentPath = ref.read(avatarPathProvider);

  await showCraftBottomSheet<void>(
    context: context,
    builder: (sheetCtx) {
      final tokens = sheetCtx.tokens;
      final l10n = sheetCtx.l10n;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.changePhotoTitle,
                style: Theme.of(sheetCtx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ListTile(
                minTileHeight: 52,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(tokens.controlRadius),
                ),
                leading: Icon(LucideIcons.camera, color: tokens.accentText),
                title: Text(l10n.takePhotoCamera),
                onTap: () async {
                  unawaited(HapticFeedback.selectionClick());
                  Navigator.of(sheetCtx).pop();
                  final file = await picker.pickImage(
                    source: ImageSource.camera,
                    maxWidth: 720,
                    imageQuality: 85,
                  );
                  if (file != null) {
                    await ref
                        .read(avatarPathProvider.notifier)
                        .updateAvatarPath(file.path);
                  }
                },
              ),
              ListTile(
                minTileHeight: 52,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(tokens.controlRadius),
                ),
                leading: Icon(LucideIcons.image, color: tokens.brandPrimary),
                title: Text(l10n.chooseFromGallery),
                onTap: () async {
                  unawaited(HapticFeedback.selectionClick());
                  Navigator.of(sheetCtx).pop();
                  final file = await picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 720,
                    imageQuality: 85,
                  );
                  if (file != null) {
                    await ref
                        .read(avatarPathProvider.notifier)
                        .updateAvatarPath(file.path);
                  }
                },
              ),
              if (currentPath != null && currentPath.isNotEmpty)
                ListTile(
                  minTileHeight: 52,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(tokens.controlRadius),
                  ),
                  leading: Icon(LucideIcons.trash2, color: tokens.danger),
                  title: Text(
                    l10n.removePhoto,
                    style: TextStyle(color: tokens.danger),
                  ),
                  onTap: () async {
                    unawaited(HapticFeedback.mediumImpact());
                    Navigator.of(sheetCtx).pop();
                    await ref
                        .read(avatarPathProvider.notifier)
                        .updateAvatarPath(null);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
