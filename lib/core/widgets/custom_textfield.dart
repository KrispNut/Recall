import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_paddings.dart';
import '../theme/textfont_styles.dart';

class CustomTextField extends StatelessWidget {
  final bool obscureText;
  final String? Function(String?)? validatorFn;
  final BuildContext context;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType type;
  final TextInputAction textInputAction;
  final TextEditingController controller;
  final Widget? suf;
  final Widget? prefix;
  final bool enabled;
  final bool isMap;
  final double borderRadius = 8;
  final int minLines;
  final int maxLines;
  final FocusNode? focusNode;
  final String hintText;
  final bool title;
  final void Function(String)? onChanged;
  final InputDecoration? decoration;
  final bool hasError;

  const CustomTextField({
    super.key,
    this.validatorFn,
    this.minLines = 1,
    this.maxLines = 1,
    this.title = true,
    required this.context,
    this.inputFormatters,
    required this.type,
    required this.textInputAction,
    required this.controller,
    this.suf,
    this.obscureText = false,
    this.isMap = false,
    this.enabled = true,
    required this.hintText,
    this.prefix,
    this.onChanged,
    this.focusNode,
    this.decoration,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final defaultDecoration = InputDecoration(
      hintText: hintText,
      hintStyle: getRegularStyle(
        fontSize: 14,
        color:
            isMap ? AppColors.textColor : AppColors.textFieldPlaceholderColor,
      ),
      filled: true,
      fillColor: AppColors.textFieldFillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: hasError
              ? AppColors.textFieldBorderErrorColor
              : AppColors.textFieldBorderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: hasError
              ? AppColors.textFieldBorderErrorColor
              : AppColors.textFieldBorderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          width: hasError ? 2 : 1,
          color: hasError
              ? AppColors.textFieldBorderErrorColor
              : AppColors.primaryColor,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          width: hasError ? 2 : 1,
          color: AppColors.textFieldBorderErrorColor,
        ),
      ),
      suffixIcon: suf,
      prefixIcon: prefix,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title)
          Text(
            hintText,
            style: getSemiBoldStyle(color: AppColors.textColor, fontSize: 12),
          ),
        if (title) padding8,
        TextFormField(
          focusNode: focusNode,
          minLines: obscureText ? 1 : minLines,
          maxLines: obscureText ? 1 : maxLines,
          enabled: enabled,
          validator: validatorFn,
          obscureText: obscureText,
          controller: controller,
          cursorErrorColor: AppColors.textFieldBorderErrorColor,
          textInputAction: textInputAction,
          keyboardType: type,
          inputFormatters: inputFormatters,
          style: getRegularStyle(
            fontSize: 14,
            color: AppColors.textColor,
          ),
          cursorColor: AppColors.textFieldCursorColor,
          onChanged: onChanged,
          decoration: decoration ?? defaultDecoration,
        ),
      ],
    );
  }
}
