import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'photo_hero.dart';

/// One card of a [SpotlightCarousel].
class SpotlightEntry {
  const SpotlightEntry({
    required this.tag,
    required this.title,
    required this.meta,
    required this.price,
    required this.image,
    required this.heroTag,
    required this.onOpen,
    this.onAdd,
  });

  /// Small caps line above the title, e.g. "Bestseller" or "Camel station".
  final String tag;
  final String title;
  final String meta;
  final String price;
  final Widget image;
  final Object heroTag;
  final VoidCallback onOpen;

  /// Adds straight to the cart; when null the + opens the detail card instead.
  final void Function(Offset? from)? onAdd;
}

/// "Hot right now": compact tinted cards, each with its dish or ride on a round plate that breaks
/// out over the card's left edge. Swiping rolls the plates and scales the side cards down; tapping
/// one sends the plate spinning into its detail card.
class SpotlightCarousel extends StatefulWidget {
  const SpotlightCarousel({super.key, required this.entries, this.height = 136});

  final List<SpotlightEntry> entries;
  final double height;

  @override
  State<SpotlightCarousel> createState() => _SpotlightCarouselState();
}

class _SpotlightCarouselState extends State<SpotlightCarousel> {
  late final PageController _pages = PageController(viewportFraction: 0.9);
  int _index = 0;

  // Warm tints from the brand: champagne, coral, sand and pearl; charcoal at night.
  static List<List<Color>> get _tints => OasisColors.isDark ? _nightTints : _dayTints;
  static const _nightTints = [
    [Color(0xFF1F1F1F), Color(0xFF161616)],
    [Color(0xFF222120), Color(0xFF171717)],
    [Color(0xFF1C1C1C), Color(0xFF242322)],
    [Color(0xFF1A1A1A), Color(0xFF202020)],
  ];
  static const _dayTints = [
    [Color(0xFFF8EAC6), Color(0xFFEDCF92)],
    [Color(0xFFFFE6DC), Color(0xFFFFC7B4)],
    [Color(0xFFF5E2BA), Color(0xFFE5C383)],
    [Color(0xFFFFF9EE), Color(0xFFF2E3C2)],
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.entries.length;
    return Column(
      children: [
        SizedBox(
          // Taller with larger text sizes, so the tag, name and price still fit.
          height: MediaQuery.textScalerOf(context).scale(widget.height),
          child: PageView.builder(
            controller: _pages,
            clipBehavior: Clip.none,
            itemCount: n,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => AnimatedBuilder(
              animation: _pages,
              builder: (context, child) {
                final page = _pages.hasClients && _pages.position.haveDimensions
                    ? _pages.page ?? _index.toDouble()
                    : _index.toDouble();
                return _Card(entry: widget.entries[i], tint: _tints[i % _tints.length], offset: page - i);
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < n; i++)
                AnimatedContainer(
                  duration: OasisMotion.chip,
                  curve: OasisMotion.ease,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    // Matte gold on the night theme (carousels may carry gold), the accent by day.
                    gradient: i == _index && !OasisColors.isDark ? OasisGradients.gold : null,
                    color: i == _index ? (OasisColors.isDark ? OasisColors.matteGold : null) : OasisColors.line,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.entry, required this.tint, required this.offset});

  final SpotlightEntry entry;
  final List<Color> tint;

  /// How far this card is from the centre, in pages (0 = centred).
  final double offset;

  static const _plate = 112.0;

  /// How far the card starts in from the plate's left edge.
  static const _inset = 30.0;

  @override
  Widget build(BuildContext context) {
    final d = offset.clamp(-1.0, 1.0);
    final a = d.abs();
    return Transform.scale(
      scale: 1 - 0.06 * a,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              left: _inset,
              child: Pressable(
                onTap: entry.onOpen,
                semanticLabel: '${entry.title}, ${entry.price}',
                scale: 0.97,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: tint),
                    borderRadius: BorderRadius.circular(26),
                    border: OasisColors.isDark ? Border.all(color: OasisColors.glassEdge) : null,
                    boxShadow: const [
                      BoxShadow(color: Color(0x267A4E0E), offset: Offset(0, 14), blurRadius: 24, spreadRadius: -12),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(_plate - _inset + 14, 14, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.tag.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OasisText.micro.copyWith(
                            color: OasisColors.isDark ? OasisColors.matteGold : OasisColors.bronze,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OasisText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          entry.meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OasisText.caption.copyWith(fontSize: 12, color: OasisColors.inkSoft),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.price,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OasisText.number.copyWith(fontSize: 16),
                              ),
                            ),
                            Builder(
                              builder: (addContext) => Pressable(
                                onTap: () {
                                  final add = entry.onAdd;
                                  if (add == null) return entry.onOpen();
                                  final box = addContext.findRenderObject() as RenderBox?;
                                  add(box?.localToGlobal(box.size.center(Offset.zero)));
                                },
                                semanticLabel: 'Add ${entry.title}',
                                scale: 0.9,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: OasisGradients.black,
                                    borderRadius: BorderRadius.circular(14),
                                    border: OasisColors.isDark ? Border.all(color: const Color(0x40FFFFFF)) : null,
                                  ),
                                  child: BrandIcon(Icons.add_rounded, color: OasisColors.onInk, size: 22),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // The plate rolls as the card slides: more than a half turn across one page.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: IgnorePointer(
                  child: Transform.translate(
                    offset: Offset(-d * 14, 0),
                    child: Transform.rotate(
                      angle: d * math.pi * 1.2,
                      child: Plate(
                        size: _plate,
                        child: PhotoHero(tag: entry.heroTag, radius: _plate / 2, turns: 1, child: entry.image),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
