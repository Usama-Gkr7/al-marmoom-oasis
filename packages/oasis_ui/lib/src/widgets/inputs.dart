import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'glass.dart';
import 'icons.dart';

/// Glass text field with a visible label above it and an optional leading icon or prefix.
class OasisTextField extends StatelessWidget {
  const OasisTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.prefixText,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.showLabel = true,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final String? prefixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool autofocus;

  /// When false the label is only read by screen readers (search fields).
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[Text(label, style: OasisText.label), const SizedBox(height: 6)],
        GlassBox(
          style: errorText != null ? GlassStyle.card.copyWith(border: OasisColors.danger) : GlassStyle.card,
          radius: OasisRadius.input,
          // A field without a visible label is a search bar: shorter, as on iPhone.
          height: showLabel ? OasisSize.field : OasisSize.search,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              if (icon != null) ...[
                BrandIcon(icon, size: OasisSize.icon, color: OasisColors.ink),
                const SizedBox(width: 10),
              ],
              if (prefixText != null) ...[
                Text(prefixText!, style: OasisText.bodyStrong.copyWith(color: OasisColors.muted)),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Semantics(
                  // A hint with the same words already names the field; reading both says it twice.
                  label: showLabel || label == hint ? null : label,
                  child: TextField(
                    controller: controller,
                    autofocus: autofocus,
                    keyboardType: keyboardType,
                    textInputAction: textInputAction,
                    autofillHints: autofillHints,
                    onChanged: onChanged,
                    onSubmitted: onSubmitted,
                    inputFormatters: inputFormatters,
                    textCapitalization: textCapitalization,
                    style: OasisText.body,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: hint,
                      hintStyle: OasisText.body.copyWith(color: OasisColors.muted.withValues(alpha: 0.7)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(errorText!, style: OasisText.caption.copyWith(color: OasisColors.danger)),
          ),
        ],
      ],
    );
  }
}
