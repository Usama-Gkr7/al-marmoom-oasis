import 'dart:js_interop';

import 'package:web/web.dart' as web;

web.AudioContext? _context;

/// A short two-note chime for a new kitchen order, made by the browser (no sound file to load).
/// Browsers only allow sound after a tap, so the kitchen turns sound on with a button first.
Future<void> playChime() async {
  final ctx = _context ??= web.AudioContext();
  if (ctx.state == 'suspended') await ctx.resume().toDart;
  final start = ctx.currentTime;
  for (final (i, freq) in const [880.0, 1318.5].indexed) {
    final osc = ctx.createOscillator()
      ..type = 'sine'
      ..frequency.value = freq;
    final gain = ctx.createGain();
    final at = start + i * 0.18;
    gain.gain
      ..setValueAtTime(0.0001, at)
      ..exponentialRampToValueAtTime(0.35, at + 0.02)
      ..exponentialRampToValueAtTime(0.0001, at + 0.35);
    osc
      ..connect(gain)
      ..start(at)
      ..stop(at + 0.4);
    gain.connect(ctx.destination);
  }
}
