/// One handout of medicine to a patient. Persisted as a JSON document in the
/// `dispenses` collection of the shared database.
class DispenseRecord {
  DispenseRecord({
    this.id = '',
    this.stockId = '',
    this.medicineName = '',
    this.strength = '',
    this.patientName = '',
    this.quantity = 0,
    this.notes = '',
    this.dispensedAtMs = 0,
  });

  /// Shared-database record id; empty until first save.
  String id;

  /// [EmergentStock.id] at the time of dispensing.
  String stockId;

  /// Snapshot in case the stock row is removed later.
  String medicineName;
  String strength;

  String patientName;
  int quantity;
  String notes;

  int dispensedAtMs;

  Map<String, dynamic> toJson() => {
    'stock_id': stockId,
    'medicine_name': medicineName,
    'strength': strength,
    'patient_name': patientName,
    'quantity': quantity,
    'notes': notes,
    'dispensed_at_ms': dispensedAtMs,
  };

  factory DispenseRecord.fromJson(Map<String, dynamic> json, String id) {
    return DispenseRecord(
      id: id,
      stockId: json['stock_id'] as String? ?? '',
      medicineName: json['medicine_name'] as String? ?? '',
      strength: json['strength'] as String? ?? '',
      patientName: json['patient_name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String? ?? '',
      dispensedAtMs: (json['dispensed_at_ms'] as num?)?.toInt() ?? 0,
    );
  }
}
