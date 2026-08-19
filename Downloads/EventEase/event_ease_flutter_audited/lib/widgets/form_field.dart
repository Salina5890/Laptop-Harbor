import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_text_styles.dart';

class AppFormField extends StatelessWidget {
  final String label;
  final String? error;
  final String? helper;
  final bool required;
  final Widget child;

  const AppFormField({
    super.key,
    required this.label,
    this.error,
    this.helper,
    this.required = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppText.body(size: 12, weight: FontWeight.w600, color: AppColors.stone700)),
            if (required)
              Text(' *', style: AppText.body(size: 12, weight: FontWeight.w800, color: AppColors.rose600)),
          ],
        ),
        const SizedBox(height: 6),
        child,
        if (error != null) ...[
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.alertCircle, size: 13, color: AppColors.rose700),
              const SizedBox(width: 5),
              Expanded(
                child: Text(error!, style: AppText.body(size: 11.5, weight: FontWeight.w600, color: AppColors.rose700)),
              ),
            ],
          ),
        ] else if (helper != null) ...[
          const SizedBox(height: 4),
          Text(helper!, style: AppText.body(size: 11.5, color: AppColors.stone500)),
        ],
      ],
    );
  }
}

class AppInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final String? placeholder;
  final IconData? icon;
  final bool hasError;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool enabled;

  const AppInput({
    super.key,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.placeholder,
    this.icon,
    this.hasError = false,
    this.obscureText = false,
    this.keyboardType,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError ? AppColors.rose400 : AppColors.stone300;
    final focusColor = hasError ? const Color(0xFFE11D48) : AppColors.forest;

    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        obscureText: obscureText,
        keyboardType: keyboardType,
        enabled: enabled,
        style: AppText.body(size: 13.5, color: AppColors.stone900),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: enabled ? AppColors.surface : AppColors.stone100,
          hintText: placeholder,
          hintStyle: AppText.body(size: 13.5, color: AppColors.stone400),
          prefixIcon: icon != null ? Icon(icon, size: 17, color: AppColors.stone400) : null,
          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: focusColor, width: 1.5)),
        ),
      ),
    );
  }
}

class AppTextarea extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? placeholder;
  final int minLines;
  final bool enabled;

  const AppTextarea({
    super.key,
    this.controller,
    this.onChanged,
    this.placeholder,
    this.minLines = 3,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      enabled: enabled,
      minLines: minLines,
      maxLines: minLines + 4,
      style: AppText.body(size: 13.5, color: AppColors.stone900),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: enabled ? AppColors.surface : AppColors.stone100,
        hintText: placeholder,
        hintStyle: AppText.body(size: 13.5, color: AppColors.stone400),
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.stone300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.stone300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.forest, width: 1.5)),
      ),
    );
  }
}

class AppSelect<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;

  const AppSelect({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stone300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(LucideIcons.chevronDown, size: 16, color: AppColors.stone400),
          style: AppText.body(size: 13.5, color: AppColors.stone900),
          items: items
              .map((e) => DropdownMenuItem<T>(value: e, child: Text(labelBuilder(e), overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
