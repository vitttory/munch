import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Traffic-light color for days until expiry.
Color productExpiryColor(int daysLeft) {
  if (daysLeft <= 0) return AppColors.danger;
  if (daysLeft <= 2) return AppColors.danger;
  if (daysLeft <= 5) return AppColors.warning;
  return AppColors.success;
}
