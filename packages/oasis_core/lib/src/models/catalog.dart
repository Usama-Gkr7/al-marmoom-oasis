enum MenuCategory {
  mains('Mains'),
  sides('Sides'),
  drinks('Drinks'),
  bites('Bites');

  const MenuCategory(this.label);
  final String label;
}

/// A dish or drink on the menu.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.priceFils,
    required this.category,
    required this.description,
    required this.art,
    this.photo,
    this.unitLabel,
    this.tags = const [],
    this.samplePrice = false,
    this.choices = const [],
  });

  final String id;
  final String name;
  final int priceFils;
  final MenuCategory category;
  final String description;

  /// Illustration key (`assets/art/<art>.png`), shown when there is no photo.
  final String art;

  /// Photo key (`assets/images/<photo>.jpg`).
  final String? photo;

  /// For example "Per plate".
  final String? unitLabel;
  final List<String> tags;

  /// True while the price is a placeholder to be confirmed.
  final bool samplePrice;

  /// Options the guest can pick for the kitchen, such as a spice level. Never change the price.
  final List<String> choices;
}

enum ActivityKind { ride, tour, henna }

/// One bookable length and price of an activity.
class ActivityOption {
  const ActivityOption({required this.priceFils, this.minutes});
  final int? minutes;
  final int priceFils;
}

/// A ride, tour or henna session.
class Activity {
  const Activity({
    required this.id,
    required this.name,
    required this.kind,
    required this.station,
    required this.options,
    required this.description,
    required this.art,
    this.photo,
    this.unitLabel,
    this.unitName = 'rider',
    this.waitMinutes = 5,
  });

  final String id;
  final String name;
  final ActivityKind kind;
  final String station;
  final List<ActivityOption> options;
  final String description;
  final String art;
  final String? photo;

  /// For example "Per hand".
  final String? unitLabel;

  /// What one unit is: "rider" or "hand".
  final String unitName;
  final int waitMinutes;

  int get fromPriceFils => options.map((o) => o.priceFils).reduce((a, b) => a < b ? a : b);
}

/// What is happening at the oasis right now: the kitchen's usual wait and the line for each ride,
/// tour and henna session (riders or hands waiting, keyed by activity id). Counts only.
class RightNow {
  const RightNow({required this.kitchenMinutes, required this.kitchenOpen, required this.waiting});
  final int kitchenMinutes;

  /// Food orders the kitchen has not finished.
  final int kitchenOpen;
  final Map<String, int> waiting;
}

enum PromoAction { openItem, addDeal, openRides, openActivity, notify }

/// A slide in the heritage offers carousel.
class Promo {
  const Promo({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.art,
    required this.action,
    this.photo,
    this.targetId,
  });

  final String tag;
  final String title;
  final String subtitle;
  final String cta;
  final String art;
  final String? photo;
  final PromoAction action;
  final String? targetId;
}

/// A venue or experience that is not bookable yet.
class ComingSoon {
  const ComingSoon({required this.name, required this.note, required this.art});
  final String name;
  final String note;
  final String art;
}
