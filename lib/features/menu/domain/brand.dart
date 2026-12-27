/// The cafés on the menu, in the order of the tabs.
enum Brand {
  house('Coffee House'),
  starbucks('Starbucks', canOrder: false),
  costa('Costa', canOrder: false),
  nescafe('Nescafé', canOrder: false),
  peets("Peet's"),
  dunkin('Dunkin');

  const Brand(this.label, {this.canOrder = true});

  final String label;

  /// Whether this app lets you order from the brand. When it does not, the
  /// screens show [orderingNotice].
  final bool canOrder;

  /// The one place for this text. Change it here to change it everywhere.
  String? get orderingNotice => canOrder
      ? null
      : 'As $label supports Israel, we have decided not to offer their '
            'products through our app. Therefore, ordering is currently '
            'unavailable.';
}
