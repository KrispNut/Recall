import '../constants/app_constants.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_paddings.dart';
import '../theme/textfont_styles.dart';

class CustomButton extends StatefulWidget {
  final Function()? onPress;
  final String text;
  final Color btnColor;
  final Color textColor;
  final Color? borderColor;
  final Color? iconColor;
  final bool isIcon;
  final double width;
  final double height;
  final IconData? iconData;
  final Widget? svgData;

  const CustomButton({
    super.key,
    required this.onPress,
    required this.text,
    required this.btnColor,
    this.textColor = Colors.white,
    this.borderColor,
    required this.isIcon,
    this.width = double.infinity,
    this.height = 48,
    this.iconColor,
    this.iconData,
    this.svgData,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _scale = 1.0;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.05,
    )..addListener(() {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (widget.onPress == null || _isLoading) return;

    await _controller.forward();
    await _controller.reverse();

    setState(() {
      _isLoading = true;
    });

    try {
      var result = widget.onPress!();

      if (result is Future) {
        await result;
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint("Button Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    _scale = 1 - _controller.value;
    Color icColor = widget.iconColor ?? AppColors.iconColor;

    return GestureDetector(
      onTap: _handleTap,
      child: Transform.scale(
        scale: _scale,
        child: Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: widget.borderColor ?? AppColors.btnColor, width: 1),
            color: widget.btnColor,
          ),
          child: Center(
            child: _buildContent(icColor),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(Color icColor) {
    if (_isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          color: widget.textColor,
          strokeWidth: 2.5,
        ),
      );
    }

    if (widget.isIcon) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          widget.svgData ??
              Icon(
                widget.iconData,
                size: 24,
                color: icColor,
              ),
          padding15,
          Text(
            widget.text,
            style: getSemiBoldStyle(
              color: widget.textColor,
              fontSize: 14,
            ),
          ),
        ],
      );
    } else {
      return Text(
        widget.text,
        style: getSemiBoldStyle(
          color: widget.textColor,
          fontSize: 14,
        ),
      );
    }
  }
}
