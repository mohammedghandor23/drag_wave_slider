import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drag_wave_slider/drag_wave_slider.dart';

Widget _wrap(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(child: SizedBox(width: 300, child: child)),
        ),
      ),
    );

/// Pumps long enough for the completion glide, the icon hold and the reset
/// animation to all finish. The wave ticker repeats while the trail is
/// visible, so `pumpAndSettle` cannot be used here.
Future<void> _settleSlider(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<bool> _alwaysTrue() async => true;

void main() {
  group('DragWaveSlider — rendering', () {
    testWidgets('renders text label', (tester) async {
      await tester.pumpWidget(
        _wrap(DragWaveSlider(text: 'Slide to Unlock', onSlideComplete: () {})),
      );
      expect(find.text('Slide to Unlock'), findsOneWidget);
    });

    testWidgets('renders textWidget when provided', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            textWidget: Text('Custom Widget Label'),
            onSlideComplete: () {},
          ),
        ),
      );
      expect(find.text('Custom Widget Label'), findsOneWidget);
    });

    testWidgets('renders thumbIcon', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide to Delete',
            thumbIcon: Icons.delete,
            onSlideComplete: () {},
          ),
        ),
      );
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('renders thumbWidget when provided', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            thumbWidget: Container(key: Key('custom_thumb'), color: Colors.red),
            onSlideComplete: () {},
          ),
        ),
      );
      expect(find.byKey(Key('custom_thumb')), findsOneWidget);
    });

    testWidgets('disabled slider shows greyed style', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Disabled',
            enabled: false,
            onSlideComplete: () {},
          ),
        ),
      );
      expect(find.text('Disabled'), findsOneWidget);
    });

    testWidgets('default thumb icon points right in LTR', (tester) async {
      await tester.pumpWidget(
        _wrap(DragWaveSlider(text: 'Slide', onSlideComplete: () {})),
      );
      expect(find.byIcon(Icons.arrow_right), findsOneWidget);
      expect(find.byIcon(Icons.arrow_left), findsNothing);
    });

    testWidgets('default thumb icon is arrow_right in RTL too', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(text: 'اسحب', onSlideComplete: () {}),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.byIcon(Icons.arrow_right), findsOneWidget);
      expect(find.byIcon(Icons.arrow_left), findsNothing);
    });
  });

  group('DragWaveSlider — textStyle', () {
    testWidgets('applies a custom textStyle over the defaults', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Styled',
            onSlideComplete: () {},
            textStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 8,
            ),
          ),
        ),
      );
      final style = tester.widget<Text>(find.text('Styled')).style!;
      expect(style.fontSize, 22);
      expect(style.fontWeight, FontWeight.w900);
      expect(style.letterSpacing, 8);
    });

    testWidgets('textStyle color wins over textColor', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Styled',
            textColor: Colors.white,
            onSlideComplete: () {},
            textStyle: const TextStyle(color: Colors.red),
          ),
        ),
      );
      final style = tester.widget<Text>(find.text('Styled')).style!;
      expect(style.color, Colors.red);
    });

    testWidgets('falls back to textColor when textStyle omits color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Styled',
            textColor: Colors.green,
            onSlideComplete: () {},
            textStyle: const TextStyle(fontSize: 30),
          ),
        ),
      );
      final style = tester.widget<Text>(find.text('Styled')).style!;
      expect(style.color, Colors.green.withValues(alpha: 0.7));
      expect(style.fontSize, 30);
    });
  });

  group('DragWaveSlider — interaction', () {
    testWidgets('disabled slider does not fire onSlideComplete on drag', (
      tester,
    ) async {
      bool called = false;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Disabled',
            enabled: false,
            onSlideComplete: () => called = true,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await tester.pump();
      expect(called, isFalse);
    });

    testWidgets('onSlideChange fires during drag', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            onSlideComplete: () {},
            onSlideChange: values.add,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(DragWaveSlider));
      final gesture = await tester.startGesture(
        Offset(rect.left + 30, rect.center.dy),
      );
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      await gesture.up();
      expect(values, isNotEmpty);
      expect(values.any((v) => v > 0.0), isTrue);
    });

    testWidgets('resetOnComplete=true resets slider after completion', (
      tester,
    ) async {
      bool completed = false;
      final changeValues = <double>[];
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: true,
            slideThreshold: 0.5,
            onSlideComplete: () => completed = true,
            onSlideChange: changeValues.add,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(200, 0));
      await tester.pump();
      expect(completed, isTrue);
      await _settleSlider(tester);
      expect(changeValues.last, equals(0.0));
    });

    testWidgets('resetOnComplete=false keeps slider at end after completion', (
      tester,
    ) async {
      bool completed = false;
      double? lastChange;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            onSlideComplete: () => completed = true,
            onSlideChange: (v) => lastChange = v,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(200, 0));
      await tester.pump();
      expect(completed, isTrue);
      await _settleSlider(tester);
      expect(lastChange, isNot(equals(0.0)));
    });

    testWidgets('an incomplete drag animates back to the start', (
      tester,
    ) async {
      final values = <double>[];
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            slideThreshold: 0.9,
            onSlideComplete: () {},
            onSlideChange: values.add,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 50));
      // Mid-flight: on its way back but not home yet.
      expect(values.last, greaterThan(0.0));
      await _settleSlider(tester);
      expect(values.last, equals(0.0));
    });
  });

  group('DragWaveSlider — completion latch', () {
    testWidgets('onSlideComplete fires once per gesture with resetOnComplete', (
      tester,
    ) async {
      int count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            slideThreshold: 0.5,
            onSlideComplete: () => count++,
            onSlideChange: (_) {},
          ),
        ),
      );
      final rect = tester.getRect(find.byType(DragWaveSlider));
      final gesture = await tester.startGesture(
        Offset(rect.left + 30, rect.center.dy),
      );
      // Keep pushing past the threshold across many pointer frames.
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(40, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await _settleSlider(tester);
      expect(count, 1);
    });

    testWidgets('onSlideComplete fires once when parked at the end', (
      tester,
    ) async {
      int count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            onSlideComplete: () => count++,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 1);

      // A second drag on the parked-at-the-end thumb must not re-fire.
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 1);
    });

    testWidgets('slider can be completed again after it resets', (
      tester,
    ) async {
      int count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            slideThreshold: 0.5,
            onSlideComplete: () => count++,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 1);

      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 2);
    });
  });

  group('DragWaveSlider — completion animation', () {
    testWidgets('thumb morphs into the completion icon', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            onSlideComplete: () {},
          ),
        ),
      );
      expect(find.byIcon(Icons.check), findsNothing);
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('completionIcon is customizable', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            completionIcon: Icons.lock,
            onSlideComplete: () {},
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.lock), findsOneWidget);
    });

    testWidgets('completion animation glides the thumb to the very end', (
      tester,
    ) async {
      double? lastChange;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            onSlideComplete: () {},
            onSlideChange: (v) => lastChange = v,
          ),
        ),
      );
      // Stop just past the threshold — the animation covers the rest.
      await tester.drag(find.byType(DragWaveSlider), Offset(150, 0));
      await _settleSlider(tester);
      expect(lastChange, equals(1.0));
    });

    testWidgets('animateCompletion=false skips the glide and the icon morph', (
      tester,
    ) async {
      double? lastChange;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            animateCompletion: false,
            slideThreshold: 0.5,
            onSlideComplete: () {},
            onSlideChange: (v) => lastChange = v,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(150, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(lastChange, lessThan(1.0));
    });

    testWidgets('no icon morph when a custom thumbWidget is used', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            thumbWidget: Container(key: Key('custom_thumb'), color: Colors.red),
            onSlideComplete: () {},
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(find.byKey(Key('custom_thumb')), findsOneWidget);
    });
  });

  group('DragWaveSlider — dragAnywhere', () {
    testWidgets('a drag started on the track moves the thumb', (tester) async {
      bool completed = false;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            slideThreshold: 0.5,
            onSlideComplete: () => completed = true,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(DragWaveSlider));
      // Start well away from the thumb, near the right end of the track.
      final gesture = await tester.startGesture(
        Offset(rect.right - 20, rect.center.dy),
      );
      await gesture.moveBy(const Offset(-250, 0));
      await gesture.moveBy(const Offset(300, 0));
      await tester.pump();
      await gesture.up();
      expect(completed, isTrue);
    });

    testWidgets('dragAnywhere=false ignores drags off the thumb', (
      tester,
    ) async {
      bool completed = false;
      final values = <double>[];
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            dragAnywhere: false,
            slideThreshold: 0.5,
            onSlideComplete: () => completed = true,
            onSlideChange: values.add,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(DragWaveSlider));
      final gesture = await tester.startGesture(
        Offset(rect.right - 20, rect.center.dy),
      );
      await gesture.moveBy(const Offset(-250, 0));
      await tester.pump();
      await gesture.up();
      expect(completed, isFalse);
      expect(values, isEmpty);
    });

    testWidgets('dragAnywhere=false still responds to drags on the thumb', (
      tester,
    ) async {
      bool completed = false;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            dragAnywhere: false,
            slideThreshold: 0.5,
            onSlideComplete: () => completed = true,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(DragWaveSlider));
      final gesture = await tester.startGesture(
        Offset(rect.left + 30, rect.center.dy),
      );
      await gesture.moveBy(const Offset(250, 0));
      await tester.pump();
      await gesture.up();
      expect(completed, isTrue);
    });
  });

  group('DragWaveSlider — waveDuration updates', () {
    testWidgets('changing waveDuration is picked up by didUpdateWidget', (
      tester,
    ) async {
      Widget build(Duration d) => _wrap(
            DragWaveSlider(
                text: 'Slide', waveDuration: d, onSlideComplete: () {}),
          );

      await tester.pumpWidget(build(const Duration(milliseconds: 1500)));
      await tester.pumpWidget(build(const Duration(milliseconds: 400)));
      await tester.pump();
      // Rebuilding with a new duration must not throw or leave a stale ticker.
      expect(tester.takeException(), isNull);
      expect(find.byType(DragWaveSlider), findsOneWidget);
    });
  });

  group('DragWaveSlider — async completion', () {
    testWidgets('shows a spinner while pending, then the completion icon', (
      tester,
    ) async {
      final completer = Completer<bool>();
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Pay',
            resetOnComplete: false,
            slideThreshold: 0.5,
            onSlideCompleteAsync: () => completer.future,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(true);
      await _settleSlider(tester);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('fires onSlideComplete before awaiting the async action', (
      tester,
    ) async {
      final order = <String>[];
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Pay',
            slideThreshold: 0.5,
            onSlideComplete: () => order.add('sync'),
            onSlideCompleteAsync: () async {
              order.add('async');
              return true;
            },
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(order, ['sync', 'async']);
    });

    testWidgets('a failed action shows the failure icon and resets', (
      tester,
    ) async {
      double? lastChange;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Pay',
            resetOnComplete: false,
            slideThreshold: 0.5,
            onSlideCompleteAsync: () async => false,
            onSlideChange: (v) => lastChange = v,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      // Past the 250ms completion glide, inside the 600ms failure hold.
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byIcon(Icons.close), findsOneWidget);

      await _settleSlider(tester);
      // Failure resets even with resetOnComplete: false.
      expect(lastChange, 0.0);
      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('a throwing action counts as a failure and is reported', (
      tester,
    ) async {
      final controller = DragWaveSliderController();
      final statuses = <DragWaveSliderStatus>[];
      controller.addListener(() => statuses.add(controller.status));
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Pay',
            slideThreshold: 0.5,
            controller: controller,
            onSlideCompleteAsync: () async => throw StateError('network down'),
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(tester.takeException(), isA<StateError>());
      expect(statuses, contains(DragWaveSliderStatus.failure));
      expect(controller.status, DragWaveSliderStatus.idle);
    });

    testWidgets('the slider cannot be dragged while loading', (tester) async {
      final completer = Completer<bool>();
      var calls = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Pay',
            slideThreshold: 0.5,
            onSlideCompleteAsync: () {
              calls++;
              return completer.future;
            },
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      await tester.drag(find.byType(DragWaveSlider), const Offset(-300, 0));
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(calls, 1);
      completer.complete(true);
      await _settleSlider(tester);
    });
  });

  group('DragWaveSlider — controller', () {
    testWidgets('complete() runs the completion flow', (tester) async {
      final controller = DragWaveSliderController();
      var count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            controller: controller,
            onSlideComplete: () => count++,
          ),
        ),
      );
      expect(controller.isAttached, isTrue);
      controller.complete();
      await _settleSlider(tester);
      expect(count, 1);
      expect(controller.status, DragWaveSliderStatus.success);
      expect(controller.value, 1.0);
    });

    testWidgets('reset() returns a parked slider to the start and re-arms it', (
      tester,
    ) async {
      final controller = DragWaveSliderController();
      var count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            resetOnComplete: false,
            slideThreshold: 0.5,
            controller: controller,
            onSlideComplete: () => count++,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(controller.value, 1.0);

      controller.reset();
      await _settleSlider(tester);
      expect(controller.value, 0.0);
      expect(controller.status, DragWaveSliderStatus.idle);

      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 2);
    });

    testWidgets('reset() while loading ignores the late result', (
      tester,
    ) async {
      final controller = DragWaveSliderController();
      final completer = Completer<bool>();
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Pay',
            resetOnComplete: false,
            slideThreshold: 0.5,
            controller: controller,
            onSlideCompleteAsync: () => completer.future,
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(controller.status, DragWaveSliderStatus.loading);

      controller.reset();
      await _settleSlider(tester);
      completer.complete(true);
      await _settleSlider(tester);
      expect(controller.status, DragWaveSliderStatus.idle);
      expect(controller.value, 0.0);
    });

    testWidgets('detaches when the slider is disposed', (tester) async {
      final controller = DragWaveSliderController();
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            controller: controller,
            onSlideComplete: () {},
          ),
        ),
      );
      await tester.pumpWidget(const SizedBox());
      expect(controller.isAttached, isFalse);
      controller.complete(); // must not throw
    });
  });

  group('DragWaveSlider — enabled toggling', () {
    testWidgets('disabling during completion does not leave it stuck', (
      tester,
    ) async {
      var count = 0;
      var enabled = true;
      late StateSetter setOuter;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return DragWaveSlider(
                text: 'Slide',
                slideThreshold: 0.5,
                enabled: enabled,
                onSlideComplete: () {
                  count++;
                  setOuter(() => enabled = false);
                },
              );
            },
          ),
        ),
      );
      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      setOuter(() => enabled = true);
      await tester.pump();

      await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 2);
    });
  });

  group('DragWaveSlider — accessibility', () {
    testWidgets('exposes a tappable button to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      var count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide to Pay',
            semanticLabel: 'Confirm payment',
            onSlideComplete: () => count++,
          ),
        ),
      );
      final node = tester.getSemantics(
        find.bySemanticsLabel('Confirm payment'),
      );
      final semantics = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Confirm payment',
        ),
      );
      expect(semantics.properties.button, isTrue);
      expect(semantics.properties.onTap, isNotNull);

      node.owner!.performAction(node.id, SemanticsAction.tap);
      await _settleSlider(tester);
      expect(count, 1);
      handle.dispose();
    });

    testWidgets('Enter on the focused slider completes it', (tester) async {
      final focusNode = FocusNode();
      var count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            focusNode: focusNode,
            onSlideComplete: () => count++,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settleSlider(tester);
      expect(count, 1);
      focusNode.dispose();
    });

    testWidgets('a disabled slider ignores keyboard activation', (
      tester,
    ) async {
      final focusNode = FocusNode();
      var count = 0;
      await tester.pumpWidget(
        _wrap(
          DragWaveSlider(
            text: 'Slide',
            enabled: false,
            focusNode: focusNode,
            onSlideComplete: () => count++,
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settleSlider(tester);
      expect(count, 0);
      focusNode.dispose();
    });
  });

  group('DragWaveSlider — haptics', () {
    Future<List<Object?>> recordHaptics(
      WidgetTester tester,
      Future<void> Function() body,
    ) async {
      final calls = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            calls.add(call.arguments);
          }
          return null;
        },
      );
      await body();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
      return calls;
    }

    testWidgets('vibrates on completion when enabled', (tester) async {
      final calls = await recordHaptics(tester, () async {
        await tester.pumpWidget(
          _wrap(
            DragWaveSlider(
              text: 'Slide',
              slideThreshold: 0.5,
              hapticFeedback: true,
              onSlideComplete: () {},
            ),
          ),
        );
        await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
        await _settleSlider(tester);
      });
      expect(calls, ['HapticFeedbackType.mediumImpact']);
    });

    testWidgets('vibrates harder on failure', (tester) async {
      final calls = await recordHaptics(tester, () async {
        await tester.pumpWidget(
          _wrap(
            DragWaveSlider(
              text: 'Slide',
              slideThreshold: 0.5,
              hapticFeedback: true,
              onSlideCompleteAsync: () async => false,
            ),
          ),
        );
        await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
        await _settleSlider(tester);
      });
      expect(calls, [
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
    });

    testWidgets('is silent by default', (tester) async {
      final calls = await recordHaptics(tester, () async {
        await tester.pumpWidget(
          _wrap(
            DragWaveSlider(
              text: 'Slide',
              slideThreshold: 0.5,
              onSlideComplete: () {},
            ),
          ),
        );
        await tester.drag(find.byType(DragWaveSlider), const Offset(300, 0));
        await _settleSlider(tester);
      });
      expect(calls, isEmpty);
    });
  });

  group('DragWaveSlider — assert', () {
    testWidgets('throws assert when no completion callback is provided', (
      tester,
    ) async {
      expect(() => DragWaveSlider(text: 'Slide'), throwsAssertionError);
    });

    testWidgets('can be built as a const widget', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DragWaveSlider(
            text: 'Const',
            onSlideCompleteAsync: _alwaysTrue,
          ),
        ),
      );
      expect(find.text('Const'), findsOneWidget);
    });
    testWidgets('throws assert when neither text nor textWidget provided', (
      tester,
    ) async {
      expect(
        () => DragWaveSlider(onSlideComplete: () {}),
        throwsAssertionError,
      );
    });

    testWidgets('throws assert when slideThreshold is above 1.0', (
      tester,
    ) async {
      expect(
        () => DragWaveSlider(
          text: 'Slide',
          slideThreshold: 1.1,
          onSlideComplete: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('throws assert when slideThreshold is zero or negative', (
      tester,
    ) async {
      expect(
        () => DragWaveSlider(
          text: 'Slide',
          slideThreshold: 0,
          onSlideComplete: () {},
        ),
        throwsAssertionError,
      );
      expect(
        () => DragWaveSlider(
          text: 'Slide',
          slideThreshold: -0.5,
          onSlideComplete: () {},
        ),
        throwsAssertionError,
      );
    });
  });
}
