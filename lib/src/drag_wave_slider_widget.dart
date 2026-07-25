import 'package:flutter/material.dart';
import 'wave_clipper.dart';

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

  /// The height of the slider.
  final double height;

  /// The amplitude of the wave animation.
  final double waveAmplitude;

  /// The duration of the wave animation cycle.
  final Duration waveDuration;

  /// The threshold (greater than 0.0, up to 1.0) at which the
  /// [onSlideComplete] callback is triggered.
  final double slideThreshold;

  /// Callback when the slider is dragged to completion.
  ///
  /// Fires exactly once per completed slide — it will not fire again until the
  /// slider has been reset and dragged again.
  final VoidCallback onSlideComplete;

  /// Called continuously as the user drags, with the current progress (0.0–1.0).
  final ValueChanged<double>? onSlideChange;

  /// Optional icon to display in the slider thumb.
  /// Ignored if [thumbWidget] is provided.
  final IconData? thumbIcon;

  /// Optional icon color for the thumb icon.
  final Color? thumbIconColor;

  /// A fully custom widget to use as the thumb.
  /// Takes priority over [thumbIcon].
  final Widget? thumbWidget;

  /// Whether the slider resets to the start after [onSlideComplete] fires.
  /// Defaults to true.
  final bool resetOnComplete;

  /// Whether the slider accepts user interaction.
  /// When false, the thumb is greyed out and dragging is disabled.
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

  /// How long the [completionIcon] stays visible before the slider resets.
  /// Only used when [animateCompletion] and [resetOnComplete] are both true.
  final Duration completionHoldDuration;

  /// The icon the thumb morphs into on completion.
  /// Only used when [animateCompletion] is true and [thumbWidget] is null.
  final IconData completionIcon;

  /// Duration of the animated snap back to the start.
  ///
  /// Set to [Duration.zero] to snap back instantly.
  final Duration resetDuration;

  /// Curve used for the animated snap back to the start.
  final Curve resetCurve;

  DragWaveSlider({
    super.key,
    this.text,
    this.textWidget,
    this.textStyle,
    required this.onSlideComplete,
    this.onSlideChange,
    this.sliderColor = Colors.blue,
    this.thumbGradient,
    this.backgroundColor = Colors.grey,
    this.textColor = Colors.white,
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
    this.resetDuration = const Duration(milliseconds: 300),
    this.resetCurve = Curves.easeOut,
  })  : assert(
          text != null || textWidget != null,
          'Provide either text or textWidget',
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
  late AnimationController _waveController;

  /// Drives the animated snap back and the completion glide.
  late AnimationController _slideController;
  Animation<double>? _slideAnimation;

  /// Latches once [DragWaveSlider.onSlideComplete] has fired so a single
  /// gesture cannot trigger it on every pointer frame.
  bool _completed = false;

  /// True while the thumb shows [DragWaveSlider.completionIcon].
  bool _showCompletionIcon = false;

  Color get _effectiveSliderColor =>
      widget.enabled ? widget.sliderColor : Colors.grey.shade400;

  TextStyle get _effectiveTextStyle {
    final base = TextStyle(
      color: widget.enabled
          ? widget.textColor.withValues(alpha: 0.7)
          : Colors.grey.shade400,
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
  }

  @override
  void didUpdateWidget(covariant DragWaveSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.waveDuration != widget.waveDuration) {
      _waveController.duration = widget.waveDuration;
      if (_waveController.isAnimating) {
        _waveController.repeat();
      }
    }
    if (oldWidget.enabled != widget.enabled) {
      if (!widget.enabled) _slideController.stop();
      _syncWaveController();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _slideController.dispose();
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

  Future<void> _animateSliderTo(
    double target,
    Duration duration,
    Curve curve,
  ) {
    if (duration == Duration.zero) {
      _setSliderValue(target);
      return Future<void>.value();
    }
    _slideAnimation = Tween<double>(begin: _sliderValue, end: target).animate(
      CurvedAnimation(parent: _slideController, curve: curve),
    );
    _slideController.duration = duration;
    return _slideController.forward(from: 0);
  }

  void _onDragStart(DragStartDetails details) {
    if (!widget.enabled) return;
    _slideController.stop();
    // Only unlatch when the thumb is back below the threshold, so a slider
    // parked at the end (resetOnComplete: false) cannot re-fire.
    if (_sliderValue < widget.slideThreshold) {
      _completed = false;
      if (_showCompletionIcon) setState(() => _showCompletionIcon = false);
    }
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

  Future<void> _handleComplete() async {
    if (_completed) return;
    _completed = true;
    widget.onSlideComplete();

    if (widget.animateCompletion) {
      await _animateSliderTo(1.0, widget.completionDuration, Curves.easeOut);
      if (!mounted) return;
      if (widget.thumbWidget == null) {
        setState(() => _showCompletionIcon = true);
      }
    }

    if (!widget.resetOnComplete) return;

    if (widget.animateCompletion) {
      await Future<void>.delayed(widget.completionHoldDuration);
      if (!mounted) return;
      setState(() => _showCompletionIcon = false);
    }
    await _reset();
    if (!mounted) return;
    _completed = false;
  }

  Future<void> _reset() {
    if (_showCompletionIcon) setState(() => _showCompletionIcon = false);
    return _animateSliderTo(0.0, widget.resetDuration, widget.resetCurve);
  }

  Widget _buildThumb(double thumbSize) {
    if (widget.thumbWidget != null) {
      return SizedBox(
        width: thumbSize,
        height: thumbSize,
        child: widget.thumbWidget,
      );
    }

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final effectiveGradient = widget.enabled
        ? (widget.thumbGradient ??
            LinearGradient(
              colors: [
                widget.sliderColor,
                widget.sliderColor,
              ],
            ))
        : LinearGradient(
            colors: [Colors.grey.shade400, Colors.grey.shade400],
          );

    final icon = _showCompletionIcon
        ? widget.completionIcon
        : (widget.thumbIcon ?? (isRtl ? Icons.arrow_right : Icons.arrow_right));

    return Container(
      width: thumbSize,
      height: thumbSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: effectiveGradient,
        boxShadow: widget.enabled
            ? [
                BoxShadow(
                  color: widget.sliderColor.withValues(alpha: 0.4),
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
        child: Icon(
          icon,
          key: ValueKey<IconData>(icon),
          color: widget.thumbIconColor ?? Colors.white,
          size: thumbSize * 0.55,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      height: widget.height,
      padding: EdgeInsets.all(widget.height * 0.1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.height / 2),
        color: widget.backgroundColor.withValues(alpha: 0.15),
        border: Border.all(
          color: _effectiveSliderColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumbSize = constraints.maxHeight;
          final maxSlide = constraints.maxWidth - thumbSize;

          final thumb = _buildThumb(thumbSize);

          final stack = Stack(
            clipBehavior: Clip.none,
            alignment: isRtl ? Alignment.centerRight : Alignment.centerLeft,
            children: [
              if (_sliderValue > 0)
                AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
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
                            begin: Alignment(
                                -5.0 + 2.0 * _waveController.value, 0),
                            end: Alignment(
                                1.0 + 2.0 * _waveController.value, 0),
                            colors: [
                              _effectiveSliderColor.withValues(alpha: 0.1),
                              _effectiveSliderColor.withValues(alpha: 0.35),
                              _effectiveSliderColor.withValues(alpha: 0.15),
                              _effectiveSliderColor.withValues(alpha: 0.4),
                              _effectiveSliderColor.withValues(alpha: 0.1),
                            ],
                            stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  _effectiveSliderColor.withValues(alpha: 0.2),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              Center(
                child: widget.textWidget ??
                    Text(widget.text!, style: _effectiveTextStyle),
              ),
              Positioned(
                left: isRtl ? null : _sliderValue * maxSlide,
                right: isRtl ? _sliderValue * maxSlide : null,
                child: widget.dragAnywhere
                    ? thumb
                    : GestureDetector(
                        onHorizontalDragStart: _onDragStart,
                        onHorizontalDragUpdate: (details) =>
                            _onDragUpdate(details, maxSlide, isRtl),
                        onHorizontalDragEnd: _onDragEnd,
                        child: thumb,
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
  }
}
