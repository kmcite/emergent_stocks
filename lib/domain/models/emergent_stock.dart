/// One medicine carried in the bag. Persisted as a JSON document in the
/// `stocks` collection of the shared database.
class EmergentStock {
  EmergentStock({
    this.id = '',
    this.name = '',
    this.count = 0,
    this.genericName = '',
    this.strength = '',
    this.expiryDateMs = 0,
    this.forEmergency = false,
    this.notes = '',
  });

  /// Shared-database record id; empty until first save.
  String id;
  String name;
  int count;
  String genericName;
  String strength;

  /// Local calendar date at midnight (`DateTime` ms); 0 = unknown expiry.
  int expiryDateMs;

  /// Kept in the bag for emergencies (e.g. epinephrine, nitroglycerin).
  bool forEmergency;

  String notes;

  Map<String, dynamic> toJson() => {
    'name': name,
    'count': count,
    'generic_name': genericName,
    'strength': strength,
    'expiry_date_ms': expiryDateMs,
    'for_emergency': forEmergency,
    'notes': notes,
  };

  factory EmergentStock.fromJson(Map<String, dynamic> json, String id) {
    return EmergentStock(
      id: id,
      name: json['name'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      genericName: json['generic_name'] as String? ?? '',
      strength: json['strength'] as String? ?? '',
      expiryDateMs: (json['expiry_date_ms'] as num?)?.toInt() ?? 0,
      forEmergency: json['for_emergency'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
    );
  }
}
