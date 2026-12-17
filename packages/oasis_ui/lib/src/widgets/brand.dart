import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

/// The leaf-and-palm mark. Use [onDark] on black or dark backgrounds.
class OasisLogoMark extends StatelessWidget {
  const OasisLogoMark({super.key, this.size = 32, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      onDark ? 'assets/brand/logo-mark-on-dark.svg' : 'assets/brand/logo-mark.svg',
      package: 'oasis_ui',
      width: size,
      height: size,
      semanticsLabel: 'Al Marmoom Oasis',
    );
  }
}

/// Arabic name واحة المرموم in Reem Kufi gold.
class OasisArabicName extends StatelessWidget {
  const OasisArabicName({super.key, this.size = 20, this.text = 'واحة المرموم'});

  final double size;
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.rtl,
    style: OasisText.arabic.copyWith(fontSize: size),
  );
}

/// Full lockup: mark, Arabic name and AL MARMOOM OASIS.
class OasisLockup extends StatelessWidget {
  const OasisLockup({super.key, this.markSize = 96, this.tagline});

  final double markSize;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Al Marmoom Oasis',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OasisLogoMark(size: markSize),
            const SizedBox(height: 10),
            OasisArabicName(size: markSize * 0.4),
            const SizedBox(height: 4),
            Text(
              'AL MARMOOM OASIS',
              style: OasisText.label.copyWith(fontWeight: FontWeight.w800, letterSpacing: 4, fontSize: 14),
            ),
            if (tagline != null) ...[const SizedBox(height: 6), Text(tagline!, style: OasisText.caption)],
          ],
        ),
      ),
    );
  }
}

/// Mark and Arabic name side by side, for headers.
class OasisHeaderLogo extends StatelessWidget {
  const OasisHeaderLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [OasisLogoMark(size: 36), SizedBox(width: 10), OasisArabicName(size: 20)],
    );
  }
}

/// Gold gradient text, for large display numbers on dark surfaces.
class GoldText extends StatelessWidget {
  const GoldText(this.text, {super.key, required this.style, this.maxLines});

  final String text;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => OasisGradients.gold.createShader(r),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: style.copyWith(color: OasisColors.onInk),
      ),
    );
  }
}
