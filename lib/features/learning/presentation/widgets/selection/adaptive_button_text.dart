import 'package:flutter/material.dart';

class AdaptiveButtonText extends StatelessWidget {
  const AdaptiveButtonText({
    super.key,
    required this.text,
    required this.textStyle,
    this.textScaler,
    this.textAlign = TextAlign.center,
    this.maxLines,
    this.softWrap = true,
  });

  final String text;
  final TextStyle textStyle;
  final TextScaler? textScaler;
  final TextAlign textAlign;
  final int? maxLines;
  final bool softWrap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: constraints.maxWidth,
            child: Text(
              text,
              textAlign: textAlign,
              softWrap: softWrap,
              maxLines: maxLines,
              style: textStyle,
              textScaler: textScaler,
            ),
          ),
        );
      },
    );
  }
}
