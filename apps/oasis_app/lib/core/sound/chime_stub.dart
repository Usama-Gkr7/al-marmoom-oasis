import 'package:flutter/services.dart';

/// A short alert for a new kitchen order. Phones and tablets use the system alert sound.
Future<void> playChime() => SystemSound.play(SystemSoundType.alert);
