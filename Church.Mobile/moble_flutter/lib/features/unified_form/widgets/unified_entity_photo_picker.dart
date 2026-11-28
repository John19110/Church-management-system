import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/media/camera_permission.dart';
import '../../../core/media/picked_image.dart';
import '../../../shared/widgets/app_network_avatar.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../models/unified_form_models.dart';
import '../utils/unified_form_field_utils.dart';

enum _PhotoSource { camera, gallery }

/// Photo control for entities whose `imageUrl` field is hidden from the text form.
class UnifiedEntityPhotoPicker extends StatelessWidget {
  final List<UnifiedFieldDto> fields;
  final PickedImage? pickedImage;
  final VoidCallback onPick;
  final double radius;
  final String? imageUrl;

  const UnifiedEntityPhotoPicker({
    super.key,
    required this.fields,
    required this.pickedImage,
    required this.onPick,
    this.radius = 48,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        GestureDetector(
          onTap: onPick,
          child: Center(
            child: pickedImage != null
                ? CircleAvatar(
                    radius: radius,
                    backgroundImage: pickedImage!.memoryImage,
                  )
                : AppNetworkAvatar(
                    imageUrl: imageUrl ?? photoUrlFromFields(fields),
                    debugTag: 'entity-photo-picker',
                    radius: radius,
                    placeholder: Icon(Icons.camera_alt, size: radius * 0.75),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.tapToChangePhoto,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Shared photo picker for Stock / Members / Servants (and related) forms.
///
/// Shows Camera and Gallery options. Camera permission is requested only when
/// the user chooses Take Photo. Returns `null` on cancel.
Future<PickedImage?> pickUnifiedEntityPhoto(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final source = await _showPhotoSourceSheet(context, l10n);
  if (source == null || !context.mounted) return null;

  try {
    switch (source) {
      case _PhotoSource.gallery:
        return await pickImageFromGallery();
      case _PhotoSource.camera:
        final allowed = await _ensureCameraReady(context, l10n);
        if (!allowed || !context.mounted) return null;
        return await pickImageFromCamera();
    }
  } catch (e, st) {
    debugPrint('pickUnifiedEntityPhoto: $e\n$st');
    if (context.mounted) {
      showErrorSnackbar(
        context,
        _photoPickerErrorMessage(e, AppLocalizations.of(context)),
      );
    }
    return null;
  }
}

Future<bool> _ensureCameraReady(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final result = await ensureCameraPermission();
  if (!context.mounted) return false;

  switch (result) {
    case CameraPermissionResult.granted:
      return true;
    case CameraPermissionResult.denied:
      showErrorSnackbar(context, l10n.cameraPermissionDenied);
      return false;
    case CameraPermissionResult.permanentlyDenied:
    case CameraPermissionResult.error:
      await _showOpenSettingsDialog(context, l10n);
      return false;
  }
}

Future<void> _showOpenSettingsDialog(
  BuildContext context,
  AppLocalizations l10n,
) async {
  final open = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.takePhoto),
      content: Text(l10n.cameraPermissionPermanentlyDenied),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.openAppSettings),
        ),
      ],
    ),
  );
  if (open == true) {
    await openCameraPermissionSettings();
  }
}

Future<_PhotoSource?> _showPhotoSourceSheet(
  BuildContext context,
  AppLocalizations l10n,
) {
  return showModalBottomSheet<_PhotoSource>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.of(ctx).pop(_PhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.of(ctx).pop(_PhotoSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: Text(l10n.cancel),
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
    },
  );
}

String _photoPickerErrorMessage(Object error, AppLocalizations l10n) {
  if (error is AppException) {
    switch (error.message) {
      case 'camera_unavailable':
        return l10n.cameraUnavailable;
      case 'camera_access_denied':
        return l10n.cameraPermissionDenied;
      case 'camera_capture_failed':
        return l10n.cameraCaptureFailed;
    }
  }
  return userFriendlyMessage(error, l10n);
}
