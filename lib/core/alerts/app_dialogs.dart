import 'package:flutter/material.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/textfont_styles.dart';

/// Simple Yes/No (or single OK) confirmation dialog.
void showCustomAlert(
  BuildContext context,
  String title,
  String content,
  VoidCallback? onTap,
  bool? isCancelButton, {
  bool barrierDismissible = true,
  IconData? icon,
  Color? accentColor,
}) {
  final bool hasCancel = isCancelButton != false;
  final IconData resolvedIcon =
      icon ?? (hasCancel ? Icons.warning_amber_rounded : Icons.info_rounded);

  showDialog<String>(
    barrierDismissible: barrierDismissible,
    context: context,
    builder: (context) {
      final Color accent = accentColor ?? AppColors.primary;
      return Dialog(
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        backgroundColor: Theme.of(context).cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Icon banner ─────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent.withOpacity(0.14),
                      accent.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: accent.withOpacity(0.30),
                        width: 2,
                      ),
                    ),
                    child: Icon(resolvedIcon, color: accent, size: 38),
                  ),
                ),
              ),

              // ── Text + buttons ──────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                child: Column(
                  children: [
                    Text(
                      title,
                      style:
                          getBoldStyle(color: AppColors.textColor, fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      content,
                      style: getMediumStyle(
                        color: AppColors.textColor.withOpacity(0.62),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    hasCancel
                        ? Row(
                            children: [
                              Expanded(
                                child: _OutlineBtn(
                                  label: 'No',
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FilledBtn(
                                  label: 'Yes',
                                  color: accent,
                                  onPressed: onTap,
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: _FilledBtn(
                              label: 'Ok',
                              color: accent,
                              onPressed:
                                  onTap ?? () => Navigator.pop(context),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Confirmation dialog shown when the user tries to exit the app.
Future<bool> showExitConfirmationDialog(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (context) {
          const Color accent = Colors.redAccent;
          return Dialog(
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            backgroundColor: Theme.of(context).cardColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Icon banner ───────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          accent.withOpacity(0.14),
                          accent.withOpacity(0.04),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accent.withOpacity(0.30),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: accent,
                          size: 38,
                        ),
                      ),
                    ),
                  ),

                  // ── Text + buttons ────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
                    child: Column(
                      children: [
                        Text(
                          'Exit App',
                          style: getBoldStyle(
                              color: AppColors.textColor, fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Are you sure you want to exit the app?',
                          style: getMediumStyle(
                            color: AppColors.textColor.withOpacity(0.62),
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: _OutlineBtn(
                                label: 'No',
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _FilledBtn(
                                label: 'Yes',
                                color: accent,
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ) ??
      false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared button helpers
// ─────────────────────────────────────────────────────────────────────────────

class _FilledBtn extends StatelessWidget {
  const _FilledBtn({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
      ),
      child: Text(
        label,
        style: getBoldStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  const _OutlineBtn({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        side: BorderSide(
          color: AppColors.textColor.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Text(
        label,
        style: getBoldStyle(color: AppColors.textColor, fontSize: 15),
      ),
    );
  }
}
