import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/page.dart';

/// Six-digit one-time code entry with resend countdown.
class VerifyCodeScreen extends ConsumerStatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  ConsumerState<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends ConsumerState<VerifyCodeScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  // Supabase allows one new code a minute.
  int _seconds = 60;
  String? _error;
  bool _busy = false;

  /// The static demo shows its fixed code; the live backend emails a real one.
  bool get _demo => ref.read(appConfigProvider).useStaticData;

  Future<void> _resend() async {
    final email = ref.read(sessionProvider).email;
    if (email == null) return;
    setState(() => _error = null);
    try {
      await ref.read(sessionProvider.notifier).sendCode(email);
      if (mounted) setState(() => _seconds = 60);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds > 0) setState(() => _seconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != 6) {
      setState(() => _error = 'Enter all 6 digits.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final existing = await ref.read(sessionProvider.notifier).verify(_code.text);
      if (mounted) context.go(existing ? '/explore' : '/details');
    } catch (e) {
      setState(() => _error = friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(sessionProvider).email ?? 'your email';
    return OasisPage(
      showBack: true,
      bottomPadding: 32,
      children: [
        const StepProgress(value: 1 / 3),
        Semantics(header: true, child: Text('Enter your code', style: OasisText.h1)),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: OasisText.caption.copyWith(fontSize: 14),
            children: [
              const TextSpan(text: 'We sent a 6-digit code to '),
              TextSpan(text: email, style: OasisText.label.copyWith(fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        GestureDetector(
          onTap: _focus.requestFocus,
          child: Stack(
            children: [
              Opacity(
                opacity: 0,
                child: TextField(
                  controller: _code,
                  focusNode: _focus,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  onChanged: (v) {
                    setState(() {});
                    if (v.length == 6) _verify();
                  },
                ),
              ),
              Semantics(
                label: 'Code, ${_code.text.length} of 6 digits entered',
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _DigitBox(
                            digit: i < _code.text.length ? _code.text[i] : '',
                            active: i == _code.text.length,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: OasisText.caption.copyWith(color: OasisColors.danger)),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _seconds > 0
                  ? Text(
                      'Resend in ${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}',
                      style: OasisText.caption,
                    )
                  : OasisLink(label: 'Resend code', onPressed: _resend),
            ),
            if (_demo)
              OasisLink(
                label: 'Use demo code',
                onPressed: () {
                  _code.text = CatalogFixtures.demoCode;
                  setState(() {});
                  _verify();
                },
              ),
          ],
        ),
        if (_demo) Text('Demo code: ${CatalogFixtures.demoCode}', style: OasisText.caption.copyWith(fontSize: 12)),
        const SizedBox(height: 20),
        OasisButton(label: 'Verify', loading: _busy, onPressed: _verify),
      ],
    );
  }
}

class _DigitBox extends StatelessWidget {
  const _DigitBox({required this.digit, required this.active});
  final String digit;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: active ? 1.04 : 1,
      duration: OasisMotion.chip,
      curve: OasisMotion.spring,
      child: GlassBox(
        style: active
            ? GlassStyle(
                fill: CssLinear(145, [OasisColors.glassFill, OasisColors.glassFill2]),
                border: OasisColors.accent,
                borderWidth: 2,
                shadows: [CssShadow(Color(0x33000000), dy: 8, blur: 20, spread: -8)],
              )
            : GlassStyle.card,
        radius: OasisRadius.input,
        height: 52,
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: OasisMotion.spring,
          transitionBuilder: (c, a) => ScaleTransition(
            scale: a,
            child: FadeTransition(opacity: a, child: c),
          ),
          child: Text(digit, key: ValueKey(digit), style: OasisText.number.copyWith(fontSize: 24)),
        ),
      ),
    );
  }
}
