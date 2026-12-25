import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// How the phone is held, as gravity in g on its x and y axes, for [Tilt.motion]. Phones only:
/// browsers ask before sharing motion, and a desktop has none, so the web keeps touch tilt.
final Stream<Offset>? deviceTilt =
    kIsWeb || !(defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android)
    ? null
    : accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
          .map((e) => Offset(e.x / 9.81, e.y / 9.81))
          .asBroadcastStream();
