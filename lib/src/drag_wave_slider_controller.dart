part of 'drag_wave_slider_widget.dart';

/// The phase a [DragWaveSlider] is in.
enum DragWaveSliderStatus {
  /// Waiting for the user, or being dragged.
  idle,

  /// The slide completed and [DragWaveSlider.onSlideCompleteAsync] is running.
  loading,

  /// The slide completed (and the async action, if any, succeeded).
  success,

  /// [DragWaveSlider.onSlideCompleteAsync] returned `false` or threw.
  failure,
}

/// Drives a [DragWaveSlider] from code and exposes its current status.
///
/// ```dart
/// final controller = DragWaveSliderController();
///
/// DragWaveSlider(
///   text: 'Slide to Pay',
///   controller: controller,
///   onSlideComplete: () {},
/// );
///
/// // Later, e.g. after the user cancels a dialog:
/// controller.reset();
/// ```
///
/// Listeners are notified whenever [status] changes, so a custom
/// `thumbWidget` can react to loading, success and failure. They are *not*
/// notified on every drag frame; use [DragWaveSlider.onSlideChange] for that.
///
/// A controller can be attached to only one slider at a time. Dispose it when
/// you no longer need it.
class DragWaveSliderController extends ChangeNotifier {
  _DragWaveSliderState? _state;

  /// Whether this controller is currently attached to a mounted slider.
  bool get isAttached => _state != null;

  /// The slider's current status, or [DragWaveSliderStatus.idle] when detached.
  DragWaveSliderStatus get status =>
      _state?._status ?? DragWaveSliderStatus.idle;

  /// The slider's current position, from 0.0 (start) to 1.0 (end).
  double get value => _state?._sliderValue ?? 0.0;

  /// Animates the slider back to the start and re-arms it.
  ///
  /// Also cancels a completion that is still in progress: if
  /// [DragWaveSlider.onSlideCompleteAsync] is running, its result is ignored.
  void reset() => _state?._reset();

  /// Completes the slider as if the user had dragged it to the end.
  ///
  /// Fires the completion callbacks. Does nothing if the slider is disabled
  /// or already completed.
  void complete() => _state?._activate();

  void _attach(_DragWaveSliderState state) {
    assert(
      _state == null || _state == state,
      'A DragWaveSliderController can only be attached to one slider at a time.',
    );
    _state = state;
  }

  void _detach(_DragWaveSliderState state) {
    if (_state == state) _state = null;
  }

  void _statusChanged() => notifyListeners();
}
