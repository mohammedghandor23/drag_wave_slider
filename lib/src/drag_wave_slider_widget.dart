import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'wave_clipper.dart';

part 'drag_wave_slider_controller.dart';

/// A customizable drag slider with wave animation effect.
///
/// This widget provides a slide-to-action interface with an animated wave trail
/// that follows the slider thumb. It supports both LTR and RTL directions.
class DragWaveSlider extends StatefulWidget {
  /// The text displayed in the slider when not dragging.
  /// Ignored if [textWidget] is provided.
  final String? text;

  /// A custom widget to display as the slider label.
  /// Takes priority over [text].
  final Widget? textWidget;

  /// Style applied to [text].
  ///
  /// Merged over the built-in default style, so you can override only the
  /// fields you care about. A `color` set here takes priority over [textColor].
  /// Ignored if [textWidget] is provided.
  final TextStyle? textStyle;

  /// The color of the slider thumb and wave animation.
  final Color sliderColor;

  /// An optional gradient for the thumb background.
  /// Takes priority over [sliderColor] for the thumb fill.
  final Gradient? thumbGradient;

  /// The background color of the slider track.
  final Color backgroundColor;

  /// The color of the text.
  final Color textColor;

  /// The color used for the thumb, trail and label while [enabled] is false.
  /// Defaults to a light grey.
  final Color? disabledColor;

  /// The height of the slider.
  final double height;

  /// The amplitude of the wave animation.
  final double waveAmplitude;

  /// The duration of the wave animation cycle.
  final Duration waveDuration;

  /// The threshold (greater than 0.0, up to 1.0) at which the slide counts
  /// as complete.
  final double slideThreshold;

  /// Called when the slider is dragged to completion.
  ///
  /// Fires exactly once per completed slide — it will not fire again until the
  /// slider has been reset and dragged again.
  ///
  /// At least one of [onSlideComplete] and [onSlideCompleteAsync] is required.
  /// If both are given, this one fires first.
  final VoidCallback? onSlideComplete;

  /// An async action to run when the slide completes, such as a payment.
  ///
  /// While the returned future is pending the thumb shows a spinner
  /// ([loadingWidget]) and the slider cannot be dragged. Return `true` on
  /// success: the thumb shows [completionIcon] and then behaves as configured
  /// by [resetOnComplete]. Return `false`, or throw, on failure: the thumb
  /// turns [failureColor], shows [failureIcon], shakes, and always resets so
  /// the user can try again. Thrown errors are reported to
  /// [FlutterError.onError].
  final Future<bool> Function()? onSlideCompleteAsync;

  /// Called continuously as the user drags, with the current progress (0.0–1.0).
  final ValueChanged<double>? onSlideChange;

  /// Optional icon to display in the slider thumb.
  /// Ignored if [thumbWidget] is provided.
  final IconData? thumbIcon;

  /// Optional icon color for the thumb icon. Also colors the default spinner.
  final Color? thumbIconColor;

  /// A fully custom widget to use as the thumb.
  /// Takes priority over [thumbIcon].
  ///
  /// The loading, success and failure visuals are not applied to a custom
  /// thumb. Listen to a [controller]'s status to build your own.
  final Widget? thumbWidget;

  /// Whether the slider resets to the start after a successful completion.
  /// Defaults to true. A failed [onSlideCompleteAsync] always resets.
  final bool resetOnComplete;

  /// Whether the slider accepts user interaction.
  /// When false, the thumb is greyed out and dragging is disabled.
  ///
  /// A completion that is already running when the slider is disabled still
  /// finishes.
  final bool enabled;

  /// Whether a drag may start anywhere on the track, not just on the thumb.
  ///
  /// The thumb follows the horizontal movement of the pointer; it does not jump
  /// to the touch position. Defaults to true.
  final bool dragAnywhere;

  /// Whether to play the completion animation: the thumb glides to the end of
  /// the track and its icon morphs into [completionIcon].
  ///
  /// When false, completion is instantaneous (the pre-0.2.0 behaviour).
  /// The icon morph is skipped when a custom [thumbWidget] is supplied.
  /// Defaults to true.
  final bool animateCompletion;

  /// Duration of the thumb's glide to the end of the track on completion.
  /// Only used when [animateCompletion] is true.
  final Duration completionDuration;

  /// How long the [completionIcon] (or [failureIcon]) stays visible before
  /// the slider resets.
  final Duration completionHoldDuration;

  /// The icon the thumb morphs into on completion.
  /// Only used when [animateCompletion] is true and [thumbWidget] is null.
  final IconData completionIcon;

  /// Shown in the thumb while [onSlideCompleteAsync] is running.
  /// Defaults to a small [CircularProgressIndicator].
  final Widget? loadingWidget;

  /// The icon the thumb shows when [onSlideCompleteAsync] fails.
  final IconData failureIcon;

  /// The thumb and trail color when [onSlideCompleteAsync] fails.
  final Color failureColor;

  /// Duration of the animated snap back to the start.
  ///
  /// Set to [Duration.zero] to snap back instantly.
  final Duration resetDuration;

  /// Curve used for the animated snap back to the start.
  final Curve resetCurve;

  /// Controls the slider from code and exposes its status.
  final DragWaveSliderController? controller;

  /// Whether to play haptic feedback on completion and on failure.
  /// Defaults to false.
  final bool hapticFeedback;

  /// The label announced by screen readers. Defaults to [text].
  ///
  /// Screen reader users activate the slider with a double tap instead of a
  /// drag. Keyboard users focus it and press Enter or Space.
  final String? semanticLabel;

  /// An optional focus node for keyboard activation.
  final FocusNode? focusNode;

  /// Whether the slider should take focus when first built.
  final bool autofocus;

  const DragWaveSlider({
    super.key,
    this.text,
    this.textWidget,
    this.textStyle,
    this.onSlideComplete,
    this.onSlideCompleteAsync,
    this.onSlideChange,
    this.sliderColor = Colors.blue,
    this.thumbGradient,
    this.backgroundColor = Colors.grey,
    this.textColor = Colors.white,
    this.disabledColor,
    this.height = 60,
    this.waveAmplitude = 3.0,
    this.waveDuration = const Duration(milliseconds: 1500),
    this.slideThreshold = 0.9,
    this.thumbIcon,
    this.thumbIconColor,
    this.thumbWidget,
    this.resetOnComplete = true,
    this.enabled = true,
    this.dragAnywhere = true,
    this.animateCompletion = true,
    this.completionDuration = const Duration(milliseconds: 250),
    this.completionHoldDuration = const Duration(milliseconds: 600),
    this.completionIcon = Icons.check,
    this.loadingWidget,
    this.failureIcon = Icons.close,
    this.failureColor = const Color(0xFFE53935),
    this.resetDuration = const Duration(milliseconds: 300),
    this.resetCurve = Curves.easeOut,
    this.controller,
    this.hapticFeedback = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  })  : assert(
          text != null || textWidget != null,
          'Provide either text or textWidget',
        ),
        assert(
          onSlideComplete != null || onSlideCompleteAsync != null,
          'Provide onSlideComplete or onSlideCompleteAsync',
        ),
        assert(
          slideThreshold > 0.0 && slideThreshold <= 1.0,
          'slideThreshold must be greater than 0.0 and at most 1.0',
        );

  @override
  State<DragWaveSlider> createState() => _DragWaveSliderState();
}

class _DragWaveSliderState extends State<DragWaveSlider>
    with TickerProviderStateMixin {
  double _sliderValue = 0;
  DragWaveSliderStatus _status = DragWaveSliderStatus.idle;
  bool _focused = false;

  late AnimationController _waveController;

  /// Drives the animated snap back and the completion glide.
  late AnimationController _slideController;
  Animation<double>? _slideAnimation;

  /// Shakes the thumb when an async completion fails.
  late AnimationController _shakeController;

  /// Latches once a completion has started so a single gesture cannot
  /// trigger it on every pointer frame.
  bool _completed = false;

  /// Bumped on every reset. A completion flow that was started under an older
  /// id has been cancelled and must stop touching state.
  int _runId = 0;

  Color get _disabledColor => widget.disabledColor ?? Colors.grey.shade400;

  Color get _effectiveSliderColor {
    if (!widget.enabled) return _disabledColor;
    if (_status == DragWaveSliderStatus.failure) return widget.failureColor;
    return widget.sliderColor;
  }

  TextStyle get _effectiveTextStyle {
    final base = TextStyle(
      color: widget.enabled
          ? widget.textColor.withValues(alpha: 0.7)
          : _disabledColor,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 2,
    );
    return widget.textStyle == null ? base : base.merge(widget.textStyle);
  }

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: widget.waveDuration,
    );
    _slideController = AnimationController(vsync: this)
      ..addListener(() {
        final animation = _slideAnimation;
        if (animation == null) return;
        _setSliderValue(animation.value);
      });
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    widget.controller?._attach(this);
  }

  @override
  void didUpdateWidget(covariant DragWaveSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
    }
    if (oldWidget.waveDuration != widget.waveDuration) {
      _waveController.duration = widget.waveDuration;
      if (_waveController.isAnimating) {
        _waveController.repeat();
      }
    }
    if (oldWidget.enabled != widget.enabled) {
      // Running animations are left to finish: stopping them here used to
      // strand a completion half way, leaving the slider stuck for good.
      _syncWaveController();
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _waveController.dispose();
    _slideController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  /// The wave only paints while the trail is visible, so keep its ticker off
  /// the rest of the time instead of repeating forever.
  void _syncWaveController() {
    final shouldRun = widget.enabled && _sliderValue > 0;
    if (shouldRun && !_waveController.isAnimating) {
      _waveController.repeat();
    } else if (!shouldRun && _waveController.isAnimating) {
      _waveController.stop();
    }
  }

  void _setSliderValue(double value, {bool notify = true}) {
    final clamped = value.clamp(0.0, 1.0);
    if (clamped == _sliderValue) return;
    setState(() => _sliderValue = clamped);
    _syncWaveController();
    if (notify) widget.onSlideChange?.call(clamped);
  }

  void _setStatus(DragWaveSliderStatus status) {
    if (_status == status) return;
    setState(() => _status = status);
    widget.controller?._statusChanged();
  }

  Future<void> _animateSliderTo(double target, Duration duration, Curve curve) {
    if (duration == Duration.zero) {
      _slideController.stop();
      _setSliderValue(target);
      return Future<void>.value();
    }
    _slideAnimation = Tween<double>(
      begin: _sliderValue,
      end: target,
    ).animate(CurvedAnimation(parent: _slideController, curve: curve));
    _slideController.duration = duration;
    return _slideController.forward(from: 0);
  }

  void _onDragStart(DragStartDetails details) {
    if (!widget.enabled || _completed) return;
    _slideController.stop();
  }

  void _onDragUpdate(DragUpdateDetails details, double maxSlide, bool isRtl) {
    if (!widget.enabled || _completed || maxSlide <= 0) return;
    final delta = details.delta.dx / maxSlide;
    _setSliderValue(isRtl ? _sliderValue - delta : _sliderValue + delta);
    if (_sliderValue >= widget.slideThreshold) _handleComplete();
  }

  void _onDragEnd(DragEndDetails details) {
    if (!widget.enabled || _completed) return;
    if (_sliderValue < widget.slideThreshold) _reset();
  }

  /// Completes the slider without a drag: keyboard, screen reader, controller.
  void _activate() {
    if (!widget.enabled || _completed) return;
    _handleComplete();
  }

  Future<void> _handleComplete() async {
    if (_completed) return;
    _completed = true;
    final runId = _runId;
    bool cancelled() => !mounted || runId != _runId;

    if (widget.hapticFeedback) HapticFeedback.mediumImpact();
    widget.onSlideComplete?.call();
    if (cancelled()) return;

    if (widget.animateCompletion) {
      await _animateSliderTo(1.0, widget.completionDuration, Curves.easeOut);
      if (cancelled()) return;
    }

    final asyncAction = widget.onSlideCompleteAsync;
    if (asyncAction != null) {
      _setStatus(DragWaveSliderStatus.loading);
      var succeeded = false;
      try {
        succeeded = await asyncAction();
      } catch (error, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'drag_wave_slider',
            context: ErrorDescription('while running onSlideCompleteAsync'),
          ),
        );
      }
      if (cancelled()) return;
      if (!succeeded) {
        await _handleFailure(cancelled);
        return;
      }
    }

    _setStatus(DragWaveSliderStatus.success);
    if (!widget.resetOnComplete) return;

    if (widget.animateCompletion) {
      await Future<void>.delayed(widget.completionHoldDuration);
      if (cancelled()) return;
    }
    await _reset();
  }

  Future<void> _handleFailure(bool Function() cancelled) async {
    _setStatus(DragWaveSliderStatus.failure);
    if (widget.hapticFeedback) HapticFeedback.heavyImpact();
    _shakeController.forward(from: 0);
    await Future<void>.delayed(widget.completionHoldDuration);
    if (cancelled()) return;
    await _reset();
  }

  /// Animates back to the start, re-arms the slider and cancels any
  /// completion flow still in progress.
  Future<void> _reset() {
    _runId++;
    _completed = false;
    _setStatus(DragWaveSliderStatus.idle);
    return _animateSliderTo(0.0, widget.resetDuration, widget.resetCurve);
  }

  Widget _buildThumbContent(double thumbSize, bool isRtl) {
    final iconColor = widget.thumbIconColor ?? Colors.white;
    Widget icon(IconData data) => Icon(
          data,
          key: ValueKey<IconData>(data),
          color: iconColor,
          size: thumbSize * 0.55,
        );

    return switch (_status) {
      DragWaveSliderStatus.loading => KeyedSubtree(
          key: const ValueKey<String>('drag_wave_slider_loading'),
          child: widget.loadingWidget ??
              SizedBox.square(
                dimension: thumbSize * 0.45,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: iconColor,
                ),
              ),
        ),
      DragWaveSliderStatus.failure => icon(widget.failureIcon),
      DragWaveSliderStatus.success when widget.animateCompletion => icon(
          widget.completionIcon,
        ),
      _ => icon(
          widget.thumbIcon ?? Icons.arrow_right,
        ),
    };
  }

  Widget _buildThumb(double thumbSize, bool isRtl) {
    if (widget.thumbWidget != null) {
      return SizedBox.square(dimension: thumbSize, child: widget.thumbWidget);
    }

    final color = _effectiveSliderColor;
    final gradient = widget.enabled && _status != DragWaveSliderStatus.failure
        ? widget.thumbGradient
        : null;

    return Container(
      width: thumbSize,
      height: thumbSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gradient == null ? color : null,
        gradient: gradient,
        boxShadow: widget.enabled
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: _buildThumbContent(thumbSize, isRtl),
      ),
    );
  }

  Widget _buildTrail(double maxSlide, double thumbSize, bool isRtl) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        final color = _effectiveSliderColor;
        final trailWidth = _sliderValue * maxSlide + thumbSize / 2;
        return ClipPath(
          clipper: WaveClipper(
            animValue: _waveController.value,
            waveAmp: widget.waveAmplitude,
            isRtl: isRtl,
          ),
          child: Container(
            width: trailWidth,
            height: thumbSize,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-5.0 + 2.0 * _waveController.value, 0),
                end: Alignment(1.0 + 2.0 * _waveController.value, 0),
                colors: [
                  color.withValues(alpha: 0.1),
                  color.withValues(alpha: 0.35),
                  color.withValues(alpha: 0.15),
                  color.withValues(alpha: 0.4),
                  color.withValues(alpha: 0.1),
                ],
                stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
              ),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final label = widget.semanticLabel ?? widget.text;

    final slider = Container(
      height: widget.height,
      padding: EdgeInsets.all(widget.height * 0.1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.height / 2),
        color: widget.backgroundColor.withValues(alpha: 0.15),
        border: Border.all(
          color: _effectiveSliderColor.withValues(alpha: _focused ? 0.9 : 0.3),
          width: _focused ? 2 : 1,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumbSize = constraints.maxHeight;
          final maxSlide = constraints.maxWidth - thumbSize;

          final thumb = _buildThumb(thumbSize, isRtl);
          final draggableThumb = widget.dragAnywhere
              ? thumb
              : GestureDetector(
                  onHorizontalDragStart: _onDragStart,
                  onHorizontalDragUpdate: (details) =>
                      _onDragUpdate(details, maxSlide, isRtl),
                  onHorizontalDragEnd: _onDragEnd,
                  child: thumb,
                );

          final stack = Stack(
            clipBehavior: Clip.none,
            alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
            children: [
              if (_sliderValue > 0) _buildTrail(maxSlide, thumbSize, isRtl),
              Center(
                child: widget.textWidget ??
                    Text(widget.text!, style: _effectiveTextStyle),
              ),
              Positioned(
                left: isRtl ? null : _sliderValue * maxSlide,
                right: isRtl ? _sliderValue * maxSlide : null,
                child: AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    final t = _shakeController.value;
                    final dx = t == 0 || t == 1
                        ? 0.0
                        : math.sin(t * math.pi * 8) * 6 * (1 - t);
                    return Transform.translate(
                      offset: Offset(dx, 0),
                      child: child,
                    );
                  },
                  child: draggableThumb,
                ),
              ),
            ],
          );

          if (!widget.dragAnywhere) return stack;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: (details) =>
                _onDragUpdate(details, maxSlide, isRtl),
            onHorizontalDragEnd: _onDragEnd,
            child: stack,
          );
        },
      ),
    );

    final canActivate = widget.enabled && !_completed;

    return FocusableActionDetector(
      enabled: widget.enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor:
          widget.enabled ? SystemMouseCursors.grab : SystemMouseCursors.basic,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _activate(),
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) => _activate(),
        ),
      },
      child: Semantics(
        container: true,
        button: true,
        enabled: widget.enabled,
        label: label,
        excludeSemantics: label != null,
        onTap: canActivate ? _activate : null,
        child: slider,
      ),
    );
  }
}
