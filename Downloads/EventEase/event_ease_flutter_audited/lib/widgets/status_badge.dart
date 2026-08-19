import 'package:flutter/material.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool small;

  const StatusBadge({super.key, required this.status, this.small = true});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();

    Color bg = AppColors.stone100;
    Color fg = AppColors.stone700;
    Color border = AppColors.stone200;
    Color dot = AppColors.rose500;
    String label = status;

    switch (normalized) {
      case 'approved':
      case 'confirmed':
      case 'active':
        bg = AppColors.emerald50;
        fg = AppColors.emerald800;
        border = const Color(0xFF6EE7B7);
        dot = AppColors.emerald600;
        label = normalized == 'active' ? 'Active' : (normalized == 'confirmed' ? 'Confirmed' : 'Approved');
        break;
      case 'pending':
      case 'pending_organizer':
        bg = AppColors.amber50;
        fg = AppColors.amber900;
        border = const Color(0xFFFCD34D);
        dot = AppColors.amber500;
        label = normalized == 'pending_organizer' ? 'Pending Organizer Approval' : 'Pending Review';
        break;
      case 'rejected':
        bg = AppColors.rose50;
        fg = AppColors.rose900;
        border = const Color(0xFFFDA4AF);
        dot = AppColors.rose500;
        label = 'Rejected';
        break;
      case 'cancelled':
      case 'inactive':
        bg = AppColors.orange50;
        fg = AppColors.orange900;
        border = const Color(0xFFFDBA74);
        dot = AppColors.rose500;
        label = normalized == 'inactive' ? 'Inactive' : 'Cancelled';
        break;
      case 'completed':
        bg = AppColors.slate100;
        fg = AppColors.slate800;
        border = const Color(0xFFCBD5E1);
        dot = AppColors.slate500;
        label = 'Completed';
        break;
      case 'attended':
        bg = AppColors.teal50;
        fg = AppColors.teal900;
        border = const Color(0xFF5EEAD4);
        dot = AppColors.teal600;
        label = 'Attended & Verified';
        break;
      default:
        label = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 9 : 11, vertical: small ? 2.5 : 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: dot)),
          const SizedBox(width: 5),
          Text(label, style: AppText.body(size: small ? 10.5 : 12, weight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}
