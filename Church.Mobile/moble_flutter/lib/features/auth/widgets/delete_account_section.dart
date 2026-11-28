import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers/shared_preferences_provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../providers/auth_providers.dart';
import '../utils/account_data_cleaner.dart';

/// Compact destructive account action for Edit Profile (bottom of the form).
class DeleteAccountSection extends ConsumerStatefulWidget {
  const DeleteAccountSection({super.key});

  @override
  ConsumerState<DeleteAccountSection> createState() =>
      _DeleteAccountSectionState();
}

class _DeleteAccountSectionState extends ConsumerState<DeleteAccountSection> {
  bool _deleting = false;

  Future<void> _requestDeletion() async {
    final l10n = AppLocalizations.of(context);
    final confirmed =
        await showDialog<bool>(
          context: context,
          barrierDismissible: !_deleting,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 40,
            ),
            title: Text(l10n.deleteAccountTitle),
            content: Text(l10n.deleteAccountWarning),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(l10n.deleteAccount),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !mounted) return;

    setState(() => _deleting = true);
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
      await AccountDataCleaner.clear(ref.read(sharedPreferencesProvider));

      ref.read(authStateProvider.notifier).state = false;
      ref.read(authSessionEpochProvider.notifier).state++;

      if (!mounted) return;
      showSuccessSnackbar(context, l10n.deleteAccountSuccess);
      context.go(AppRoutes.login);
    } catch (error) {
      if (!mounted) return;
      final message =
          error is ApiException &&
              (error.statusCode == null || error.statusCode! >= 500)
          ? l10n.deleteAccountFailure
          : userFriendlyMessage(error, l10n);
      showErrorSnackbar(
        context,
        message.trim().isEmpty ? l10n.deleteAccountFailure : message,
      );
      setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: TextButton(
        onPressed: _deleting ? null : _requestDeletion,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.danger,
          disabledForegroundColor: AppColors.danger.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        child: _deleting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.danger,
                ),
              )
            : Text(l10n.deleteAccount),
      ),
    );
  }
}
