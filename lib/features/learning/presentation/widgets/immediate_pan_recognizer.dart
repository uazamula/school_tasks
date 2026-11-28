import 'package:flutter/gestures.dart';

/// Pan, що виграє арену жестів після першого ж руху, тому батьківський
/// скрол не перехоплює вертикальне перетягування по торту.
class ImmediatePanRecognizer extends PanGestureRecognizer {
  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) => true;
}
