import 'package:flutter/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/common/widgets/gestures.dart';

void main() {
  testWidgets('two overlapping taps replace left click without stealing drags',
      (tester) async {
    final clicks = <String>[];
    await tester.pumpWidget(RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        RemoteContextTap: GestureRecognizerFactoryWithHandlers<RemoteContextTap>(
            () => RemoteContextTap(), (r) => r.onTap = () => clicks.add('right')),
        TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            () => TapGestureRecognizer(), (r) => r.onTap = () => clicks.add('left')),
        DoubleTapGestureRecognizer: GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
            () => DoubleTapGestureRecognizer(), (r) => r.onDoubleTap = () => clicks.add('double')),
        CustomTouchGestureRecognizer: GestureRecognizerFactoryWithHandlers<CustomTouchGestureRecognizer>(
            () => CustomTouchGestureRecognizer(), (r) {}),
      },
    ));
    const a = Offset(50, 50);
    const b = Offset(110, 50);
    for (final reverse in [false, true]) {
      final one = await tester.startGesture(a);
      final two = await tester.startGesture(b);
      await (reverse ? two : one).up();
      await (reverse ? one : two).up();
      await tester.pumpAndSettle();
    }
    expect(clicks, ['right', 'right']);
    final one = await tester.startGesture(a);
    final two = await tester.startGesture(b);
    await one.moveBy(const Offset(0, 60));
    await two.moveBy(const Offset(0, 60));
    await one.up();
    await two.up();
    await tester.tapAt(a);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(clicks, ['right', 'right', 'left']);
  });
}
