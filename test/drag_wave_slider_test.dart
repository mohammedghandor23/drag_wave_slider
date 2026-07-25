import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drag_wave_slider/drag_wave_slider.dart';

Widget _wrap(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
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

void main() {
  group('DragWaveSlider — rendering', () {
    testWidgets('renders text label', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide to Unlock',
        onSlideComplete: () {},
      )));
      expect(find.text('Slide to Unlock'), findsOneWidget);
    });

    testWidgets('renders textWidget when provided', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        textWidget: Text('Custom Widget Label'),
        onSlideComplete: () {},
      )));
      expect(find.text('Custom Widget Label'), findsOneWidget);
    });

    testWidgets('renders thumbIcon', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide to Delete',
        thumbIcon: Icons.delete,
        onSlideComplete: () {},
      )));
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('renders thumbWidget when provided', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        thumbWidget: Container(key: Key('custom_thumb'), color: Colors.red),
        onSlideComplete: () {},
      )));
      expect(find.byKey(Key('custom_thumb')), findsOneWidget);
    });

    testWidgets('disabled slider shows greyed style', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Disabled',
        enabled: false,
        onSlideComplete: () {},
      )));
      expect(find.text('Disabled'), findsOneWidget);
    });

    testWidgets('default thumb icon points right in LTR', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        onSlideComplete: () {},
      )));
      expect(find.byIcon(Icons.arrow_right), findsOneWidget);
      expect(find.byIcon(Icons.arrow_left), findsNothing);
    });

    testWidgets('default thumb icon points left in RTL', (tester) async {
      await tester.pumpWidget(_wrap(
        DragWaveSlider(text: 'اسحب', onSlideComplete: () {}),
        direction: TextDirection.rtl,
      ));
      expect(find.byIcon(Icons.arrow_left), findsOneWidget);
      expect(find.byIcon(Icons.arrow_right), findsNothing);
    });
  });

  group('DragWaveSlider — textStyle', () {
    testWidgets('applies a custom textStyle over the defaults', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Styled',
        onSlideComplete: () {},
        textStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 8,
        ),
      )));
      final style = tester.widget<Text>(find.text('Styled')).style!;
      expect(style.fontSize, 22);
      expect(style.fontWeight, FontWeight.w900);
      expect(style.letterSpacing, 8);
    });

    testWidgets('textStyle color wins over textColor', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Styled',
        textColor: Colors.white,
        onSlideComplete: () {},
        textStyle: const TextStyle(color: Colors.red),
      )));
      final style = tester.widget<Text>(find.text('Styled')).style!;
      expect(style.color, Colors.red);
    });

    testWidgets('falls back to textColor when textStyle omits color',
        (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Styled',
        textColor: Colors.green,
        onSlideComplete: () {},
        textStyle: const TextStyle(fontSize: 30),
      )));
      final style = tester.widget<Text>(find.text('Styled')).style!;
      expect(style.color, Colors.green.withValues(alpha: 0.7));
      expect(style.fontSize, 30);
    });
  });

  group('DragWaveSlider — interaction', () {
    testWidgets('disabled slider does not fire onSlideComplete on drag',
        (tester) async {
      bool called = false;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Disabled',
        enabled: false,
        onSlideComplete: () => called = true,
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await tester.pump();
      expect(called, isFalse);
    });

    testWidgets('onSlideChange fires during drag', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        onSlideComplete: () {},
        onSlideChange: values.add,
      )));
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

    testWidgets('resetOnComplete=true resets slider after completion',
        (tester) async {
      bool completed = false;
      final changeValues = <double>[];
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: true,
        slideThreshold: 0.5,
        onSlideComplete: () => completed = true,
        onSlideChange: changeValues.add,
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(200, 0));
      await tester.pump();
      expect(completed, isTrue);
      await _settleSlider(tester);
      expect(changeValues.last, equals(0.0));
    });

    testWidgets('resetOnComplete=false keeps slider at end after completion',
        (tester) async {
      bool completed = false;
      double? lastChange;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        slideThreshold: 0.5,
        onSlideComplete: () => completed = true,
        onSlideChange: (v) => lastChange = v,
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(200, 0));
      await tester.pump();
      expect(completed, isTrue);
      await _settleSlider(tester);
      expect(lastChange, isNot(equals(0.0)));
    });

    testWidgets('an incomplete drag animates back to the start',
        (tester) async {
      final values = <double>[];
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        slideThreshold: 0.9,
        onSlideComplete: () {},
        onSlideChange: values.add,
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 50));
      // Mid-flight: on its way back but not home yet.
      expect(values.last, greaterThan(0.0));
      await _settleSlider(tester);
      expect(values.last, equals(0.0));
    });
  });

  group('DragWaveSlider — completion latch', () {
    testWidgets('onSlideComplete fires once per gesture with resetOnComplete',
        (tester) async {
      int count = 0;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        slideThreshold: 0.5,
        onSlideComplete: () => count++,
        onSlideChange: (_) {},
      )));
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

    testWidgets('onSlideComplete fires once when parked at the end',
        (tester) async {
      int count = 0;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        slideThreshold: 0.5,
        onSlideComplete: () => count++,
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 1);

      // A second drag on the parked-at-the-end thumb must not re-fire.
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(count, 1);
    });

    testWidgets('slider can be completed again after it resets',
        (tester) async {
      int count = 0;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        slideThreshold: 0.5,
        onSlideComplete: () => count++,
      )));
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
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        slideThreshold: 0.5,
        onSlideComplete: () {},
      )));
      expect(find.byIcon(Icons.check), findsNothing);
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('completionIcon is customizable', (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        slideThreshold: 0.5,
        completionIcon: Icons.lock,
        onSlideComplete: () {},
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.lock), findsOneWidget);
    });

    testWidgets('completion animation glides the thumb to the very end',
        (tester) async {
      double? lastChange;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        slideThreshold: 0.5,
        onSlideComplete: () {},
        onSlideChange: (v) => lastChange = v,
      )));
      // Stop just past the threshold — the animation covers the rest.
      await tester.drag(find.byType(DragWaveSlider), Offset(150, 0));
      await _settleSlider(tester);
      expect(lastChange, equals(1.0));
    });

    testWidgets('animateCompletion=false skips the glide and the icon morph',
        (tester) async {
      double? lastChange;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        animateCompletion: false,
        slideThreshold: 0.5,
        onSlideComplete: () {},
        onSlideChange: (v) => lastChange = v,
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(150, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(lastChange, lessThan(1.0));
    });

    testWidgets('no icon morph when a custom thumbWidget is used',
        (tester) async {
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        resetOnComplete: false,
        slideThreshold: 0.5,
        thumbWidget: Container(key: Key('custom_thumb'), color: Colors.red),
        onSlideComplete: () {},
      )));
      await tester.drag(find.byType(DragWaveSlider), Offset(300, 0));
      await _settleSlider(tester);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(find.byKey(Key('custom_thumb')), findsOneWidget);
    });
  });

  group('DragWaveSlider — dragAnywhere', () {
    testWidgets('a drag started on the track moves the thumb', (tester) async {
      bool completed = false;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        slideThreshold: 0.5,
        onSlideComplete: () => completed = true,
      )));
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

    testWidgets('dragAnywhere=false ignores drags off the thumb',
        (tester) async {
      bool completed = false;
      final values = <double>[];
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        dragAnywhere: false,
        slideThreshold: 0.5,
        onSlideComplete: () => completed = true,
        onSlideChange: values.add,
      )));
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

    testWidgets('dragAnywhere=false still responds to drags on the thumb',
        (tester) async {
      bool completed = false;
      await tester.pumpWidget(_wrap(DragWaveSlider(
        text: 'Slide',
        dragAnywhere: false,
        slideThreshold: 0.5,
        onSlideComplete: () => completed = true,
      )));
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
    testWidgets('changing waveDuration is picked up by didUpdateWidget',
        (tester) async {
      Widget build(Duration d) => _wrap(DragWaveSlider(
            text: 'Slide',
            waveDuration: d,
            onSlideComplete: () {},
          ));

      await tester.pumpWidget(build(const Duration(milliseconds: 1500)));
      await tester.pumpWidget(build(const Duration(milliseconds: 400)));
      await tester.pump();
      // Rebuilding with a new duration must not throw or leave a stale ticker.
      expect(tester.takeException(), isNull);
      expect(find.byType(DragWaveSlider), findsOneWidget);
    });
  });

  group('DragWaveSlider — assert', () {
    testWidgets('throws assert when neither text nor textWidget provided',
        (tester) async {
      expect(
        () => DragWaveSlider(onSlideComplete: () {}),
        throwsAssertionError,
      );
    });

    testWidgets('throws assert when slideThreshold is above 1.0',
        (tester) async {
      expect(
        () => DragWaveSlider(
          text: 'Slide',
          slideThreshold: 1.1,
          onSlideComplete: () {},
        ),
        throwsAssertionError,
      );
    });

    testWidgets('throws assert when slideThreshold is zero or negative',
        (tester) async {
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
