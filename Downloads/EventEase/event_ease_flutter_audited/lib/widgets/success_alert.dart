import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';

/// Shows a success snackbar with a consistent style.
///
/// The snackbar has a green background, rounded corners, and a short duration.
/// It can be called from anywhere with a `BuildContext`.
void showSuccessAlert(BuildContext context, String message) {
  // Ensure any existing snackbar is removed before showing a new one.
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppText.body(size: 13, weight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: AppColors.emerald600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
}
