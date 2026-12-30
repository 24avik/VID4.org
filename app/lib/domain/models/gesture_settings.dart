import 'dart:convert';

/// Sensitivity & individual toggles for all 10 Vid4.org video player gestures.
class GestureSettings {
  const GestureSettings({
    this.sensitivity = 1.0, // 0.4 .. 2.0
    this.singleTapToggleControls = true,
    this.doubleTapSeekLeft = true,
    this.doubleTapSeekRight = true,
    this.verticalSwipeBrightness = true,
    this.verticalSwipeVolume = true,
    this.horizontalSwipeSeek = true,
    this.pinchZoom = true,
    this.pinchFit = true,
    this.longPressDoubleSpeed = true,
    this.twoFingerTapLock = true,
    this.seekStepSeconds = 10,
  });

  final double sensitivity;
  final bool singleTapToggleControls;
  final bool doubleTapSeekLeft;
  final bool doubleTapSeekRight;
  final bool verticalSwipeBrightness;
  final bool verticalSwipeVolume;
  final bool horizontalSwipeSeek;
  final bool pinchZoom;
  final bool pinchFit;
  final bool longPressDoubleSpeed;
  final bool twoFingerTapLock;
  final int seekStepSeconds;

  GestureSettings copyWith({
    double? sensitivity,
    bool? singleTapToggleControls,
    bool? doubleTapSeekLeft,
    bool? doubleTapSeekRight,
    bool? verticalSwipeBrightness,
    bool? verticalSwipeVolume,
    bool? horizontalSwipeSeek,
    bool? pinchZoom,
    bool? pinchFit,
    bool? longPressDoubleSpeed,
    bool? twoFingerTapLock,
    int? seekStepSeconds,
  }) {
    return GestureSettings(
      sensitivity: (sensitivity ?? this.sensitivity).clamp(0.4, 2.0),
      singleTapToggleControls: singleTapToggleControls ?? this.singleTapToggleControls,
      doubleTapSeekLeft: doubleTapSeekLeft ?? this.doubleTapSeekLeft,
      doubleTapSeekRight: doubleTapSeekRight ?? this.doubleTapSeekRight,
      verticalSwipeBrightness: verticalSwipeBrightness ?? this.verticalSwipeBrightness,
      verticalSwipeVolume: verticalSwipeVolume ?? this.verticalSwipeVolume,
      horizontalSwipeSeek: horizontalSwipeSeek ?? this.horizontalSwipeSeek,
      pinchZoom: pinchZoom ?? this.pinchZoom,
      pinchFit: pinchFit ?? this.pinchFit,
      longPressDoubleSpeed: longPressDoubleSpeed ?? this.longPressDoubleSpeed,
      twoFingerTapLock: twoFingerTapLock ?? this.twoFingerTapLock,
      seekStepSeconds: (seekStepSeconds ?? this.seekStepSeconds).clamp(5, 60),
    );
  }

  Map<String, dynamic> toJson() => {
        'sensitivity': sensitivity,
        'singleTapToggleControls': singleTapToggleControls,
        'doubleTapSeekLeft': doubleTapSeekLeft,
        'doubleTapSeekRight': doubleTapSeekRight,
        'verticalSwipeBrightness': verticalSwipeBrightness,
        'verticalSwipeVolume': verticalSwipeVolume,
        'horizontalSwipeSeek': horizontalSwipeSeek,
        'pinchZoom': pinchZoom,
        'pinchFit': pinchFit,
        'longPressDoubleSpeed': longPressDoubleSpeed,
        'twoFingerTapLock': twoFingerTapLock,
        'seekStepSeconds': seekStepSeconds,
      };

  factory GestureSettings.fromJson(Map<String, dynamic> json) => GestureSettings(
        sensitivity: (json['sensitivity'] as num?)?.toDouble() ?? 1.0,
        singleTapToggleControls: json['singleTapToggleControls'] as bool? ?? true,
        doubleTapSeekLeft: json['doubleTapSeekLeft'] as bool? ?? true,
        doubleTapSeekRight: json['doubleTapSeekRight'] as bool? ?? true,
        verticalSwipeBrightness: json['verticalSwipeBrightness'] as bool? ?? true,
        verticalSwipeVolume: json['verticalSwipeVolume'] as bool? ?? true,
        horizontalSwipeSeek: json['horizontalSwipeSeek'] as bool? ?? true,
        pinchZoom: json['pinchZoom'] as bool? ?? true,
        pinchFit: json['pinchFit'] as bool? ?? true,
        longPressDoubleSpeed: json['longPressDoubleSpeed'] as bool? ?? true,
        twoFingerTapLock: json['twoFingerTapLock'] as bool? ?? true,
        seekStepSeconds: (json['seekStepSeconds'] as num?)?.toInt() ?? 10,
      );

  String encode() => jsonEncode(toJson());
}
