# Drag Wave Slider

A beautiful and customizable drag slider widget with animated wave trail effect for Flutter applications. Perfect for slide-to-action interactions like "slide to unlock", "slide to confirm", or any action that requires deliberate user input.

## Features

- **Animated Wave Trail**: Beautiful wave animation that follows the slider thumb
- **Async Actions**: Built-in loading, success and failure states for "slide to pay" style flows
- **Controller**: Reset or complete the slider from code, and listen to its status
- **Accessible**: Works with screen readers and the keyboard (Enter / Space)
- **Haptic Feedback**: Optional vibration on completion and failure
- **Completion Animation**: The thumb glides to the end and morphs into a checkmark on success
- **Drag Anywhere**: Start a drag anywhere on the track, not just on the thumb
- **Live Progress Callback**: React in real-time to drag position via `onSlideChange`
- **Animated Snap Back**: Releasing early springs the thumb home with a configurable duration and curve
- **Custom Text Style**: Full `TextStyle` control over the label via `textStyle`
- **Reset Control**: Choose whether the thumb snaps back or stays at the end after completion
- **Enable / Disable**: Fully disable interaction with a greyed-out visual state
- **Custom Thumb Widget**: Use any Flutter widget as the slider thumb
- **Custom Label Widget**: Use any Flutter widget as the slider label
- **Thumb Gradient**: Apply a gradient fill to the thumb instead of a flat color
- **RTL Support**: Works seamlessly with right-to-left layouts
- **Smooth Performance**: Wave path uses Bézier curves instead of per-pixel rendering
- **Zero Dependencies**: Only depends on Flutter SDK

## Screenshots

### LTR (Left-to-Right)
![LTR Example](assets/ltr_example.png)
![LTR Example](assets/ltr_example.gif)

### RTL (Right-to-Left)
![RTL Example](assets/rtl_example.png)

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  drag_wave_slider: ^0.3.0
```

## Usage

```dart
import 'package:drag_wave_slider/drag_wave_slider.dart';
```

### Basic

```dart
DragWaveSlider(
  text: 'Slide to Unlock',
  sliderColor: Colors.blue,
  backgroundColor: Colors.grey,
  textColor: Colors.white,
  onSlideComplete: () {
    print('Unlocked!');
  },
)
```

### Async action — loading, success and failure

Use `onSlideCompleteAsync` when the slide starts real work, such as a payment.
The thumb shows a spinner until the future finishes. Return `true` for success
or `false` for failure: on failure the thumb turns red, shakes and resets so the
user can retry. A thrown error counts as a failure.

```dart
DragWaveSlider(
  text: 'SLIDE TO PAY \$49',
  thumbIcon: Icons.payment,
  hapticFeedback: true,
  onSlideCompleteAsync: () async {
    final result = await paymentApi.charge(49);
    return result.isApproved;
  },
)
```

### Controlling the slider with `DragWaveSliderController`

```dart
final controller = DragWaveSliderController();

DragWaveSlider(
  text: 'Slide to Lock',
  controller: controller,
  resetOnComplete: false,
  onSlideComplete: () {},
)

controller.reset();     // back to the start, re-armed
controller.complete();  // complete it from code
controller.status;      // idle, loading, success or failure
controller.value;       // 0.0 – 1.0
```

The controller is a `ChangeNotifier` that notifies when `status` changes, so you
can rebuild a custom `thumbWidget` with `ListenableBuilder`. Remember to
`dispose()` it.

### Accessibility

Screen reader users activate the slider with a double tap, and keyboard users
focus it and press Enter or Space. The announced label defaults to `text`; set
`semanticLabel` when `text` is not descriptive enough, or when you use
`textWidget`.

```dart
DragWaveSlider(
  text: 'SLIDE TO PAY',
  semanticLabel: 'Pay 49 dollars',
  onSlideComplete: () {},
)
```

### Live progress with `onSlideChange`

```dart
DragWaveSlider(
  text: 'Drag me',
  sliderColor: Colors.orange,
  onSlideComplete: () {},
  onSlideChange: (double value) {
    // value is 0.0 – 1.0
    print('Progress: ${(value * 100).toStringAsFixed(1)}%');
  },
)
```

### Keep thumb at end (`resetOnComplete: false`)

```dart
DragWaveSlider(
  text: 'Slide to Confirm',
  sliderColor: Colors.green,
  resetOnComplete: false,
  onSlideComplete: () {
    // thumb stays at the end position
  },
)
```

### Completion animation

On completion the thumb glides to the end of the track and its icon morphs into
`completionIcon`. Turn it off with `animateCompletion: false`.

```dart
DragWaveSlider(
  text: 'Slide to Archive',
  sliderColor: Colors.amber,
  thumbIcon: Icons.archive_outlined,
  completionIcon: Icons.done_all,
  completionDuration: const Duration(milliseconds: 250),
  completionHoldDuration: const Duration(seconds: 1),
  onSlideComplete: () {},
)
```

```dart
// Instant completion — no glide, no checkmark
DragWaveSlider(
  text: 'Instant',
  animateCompletion: false,
  onSlideComplete: () {},
)
```

> The icon morph is skipped when you supply a custom `thumbWidget`, since the
> package cannot know how to restyle your widget.

### Custom text style

`textStyle` is merged over the built-in defaults, so you only set what you want
to change. A `color` here takes priority over `textColor`.

```dart
DragWaveSlider(
  text: 'SLIDE TO SEND',
  textStyle: TextStyle(
    color: Colors.blueGrey.shade900,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 4,
  ),
  onSlideComplete: () {},
)
```

### Drag anywhere on the track

By default a drag may start anywhere on the track — the thumb follows the
horizontal movement of your finger. Set `dragAnywhere: false` to require the
gesture to start on the thumb itself.

```dart
DragWaveSlider(
  text: 'Grab the Thumb',
  dragAnywhere: false,
  onSlideComplete: () {},
)
```

### Snap back animation

Releasing before the threshold animates the thumb back to the start.

```dart
DragWaveSlider(
  text: 'Let Go Half Way',
  resetDuration: const Duration(milliseconds: 900),
  resetCurve: Curves.elasticOut,
  onSlideComplete: () {},
)

// Or snap back instantly
DragWaveSlider(
  text: 'No Animation',
  resetDuration: Duration.zero,
  onSlideComplete: () {},
)
```

### Disabled state

```dart
DragWaveSlider(
  text: 'Unavailable',
  enabled: false,
  onSlideComplete: () {},
)
```

### Thumb gradient

```dart
DragWaveSlider(
  text: 'Slide to Pay',
  sliderColor: Colors.teal,
  thumbIcon: Icons.payment,
  thumbGradient: LinearGradient(
    colors: [Colors.teal, Colors.cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  onSlideComplete: () {},
)
```

### Custom thumb widget

```dart
DragWaveSlider(
  text: 'Custom Thumb',
  sliderColor: Colors.deepPurple,
  thumbWidget: Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [Colors.deepPurple, Colors.pink],
      ),
    ),
    child: Icon(Icons.star, color: Colors.white),
  ),
  onSlideComplete: () {},
)
```

### Custom label widget

```dart
DragWaveSlider(
  textWidget: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.lock_open, size: 16, color: Colors.green),
      SizedBox(width: 6),
      Text('SLIDE TO UNLOCK',
          style: TextStyle(color: Colors.green, letterSpacing: 1.5)),
    ],
  ),
  sliderColor: Colors.green,
  onSlideComplete: () {},
)
```

### RTL support

```dart
Directionality(
  textDirection: TextDirection.rtl,
  child: DragWaveSlider(
    text: 'اسحب للفتح',
    sliderColor: Colors.purple,
    onSlideComplete: () {},
  ),
)
```

## Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `text` | `String?` | — | Text label (required if `textWidget` is not set) |
| `textWidget` | `Widget?` | `null` | Custom widget label (overrides `text`) |
| `textStyle` | `TextStyle?` | `null` | Style merged over the default label style |
| `onSlideComplete` | `VoidCallback?` | `null` | Fires once per completed slide, when the threshold is reached |
| `onSlideCompleteAsync` | `Future<bool> Function()?` | `null` | Async action run on completion; shows loading, then success (`true`) or failure (`false`). One of the two callbacks is required |
| `onSlideChange` | `ValueChanged<double>?` | `null` | Fires continuously with drag progress (0.0–1.0) |
| `resetOnComplete` | `bool` | `true` | Whether the thumb resets to start after completion |
| `enabled` | `bool` | `true` | Whether the slider accepts user interaction |
| `sliderColor` | `Color` | `Colors.blue` | Color of slider thumb and wave trail |
| `thumbGradient` | `Gradient?` | `null` | Gradient fill for the thumb (overrides `sliderColor` on thumb) |
| `thumbWidget` | `Widget?` | `null` | Fully custom thumb widget (overrides `thumbIcon`) |
| `thumbIcon` | `IconData?` | `null` | Icon displayed inside the thumb |
| `thumbIconColor` | `Color?` | `null` | Color of the thumb icon |
| `backgroundColor` | `Color` | `Colors.grey` | Background color of the slider track |
| `textColor` | `Color` | `Colors.white` | Color of the text label |
| `height` | `double` | `60` | Height of the slider |
| `waveAmplitude` | `double` | `3.0` | Amplitude of the wave animation |
| `waveDuration` | `Duration` | `1500ms` | Duration of one wave animation cycle |
| `slideThreshold` | `double` | `0.9` | Drag fraction that triggers `onSlideComplete`. Must be `> 0.0` and `<= 1.0` |
| `dragAnywhere` | `bool` | `true` | Whether a drag may start anywhere on the track, not just on the thumb |
| `animateCompletion` | `bool` | `true` | Whether to glide the thumb to the end and morph its icon on completion |
| `completionDuration` | `Duration` | `250ms` | Duration of the completion glide |
| `completionHoldDuration` | `Duration` | `600ms` | How long the completion or failure icon stays before resetting |
| `completionIcon` | `IconData` | `Icons.check` | Icon the thumb morphs into on completion |
| `resetDuration` | `Duration` | `300ms` | Duration of the snap back to start (`Duration.zero` for instant) |
| `resetCurve` | `Curve` | `Curves.easeOut` | Curve of the snap back to start |
| `loadingWidget` | `Widget?` | spinner | Shown in the thumb while `onSlideCompleteAsync` runs |
| `failureIcon` | `IconData` | `Icons.close` | Icon shown when `onSlideCompleteAsync` fails |
| `failureColor` | `Color` | red | Thumb and trail color when `onSlideCompleteAsync` fails |
| `disabledColor` | `Color?` | light grey | Thumb, trail and label color when `enabled` is false |
| `controller` | `DragWaveSliderController?` | `null` | Reset or complete the slider from code and read its status |
| `hapticFeedback` | `bool` | `false` | Vibrate on completion and on failure |
| `semanticLabel` | `String?` | `text` | Label announced by screen readers |
| `focusNode` | `FocusNode?` | `null` | Focus node for keyboard activation |
| `autofocus` | `bool` | `false` | Whether the slider takes focus when first built |

## Example

See the `/example` directory for a complete demo app showcasing all configurations.

## License

MIT License - see LICENSE file for details.
