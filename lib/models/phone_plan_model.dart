class PhonePlan {
  final String planId;
  final String name;
  final int gb;
  final int minutes;
  final int sms;
  final int price;

  PhonePlan({
    required this.planId,
    required this.name,
    required this.gb,
    required this.minutes,
    required this.sms,
    required this.price,
  });

  factory PhonePlan.fromFirestore(
      Map<String, dynamic> data, String documentId) {
    return PhonePlan(
      planId: documentId,
      name: data['name'] ?? 'Unknown',
      minutes: data['minutes'] ?? 0,
      sms: data['sms'] ?? 0,
      gb: data['gb'] ?? 0,
      price: data['price'] ?? 0,
    );
  }
}
