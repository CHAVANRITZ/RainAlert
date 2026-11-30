
class AlertModel {
  final String id;
  final String deviceId;
  final String alertType;
  final String message;
  final bool isRead;
  final DateTime triggeredAt;

  AlertModel({
    required this.id,
    required this.deviceId,
    required this.alertType,
    required this.message,
    required this.isRead,
    required this.triggeredAt,
  });

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: json['_id'] ?? '',
      deviceId: json['deviceId'] ?? '',
      alertType: json['alertType'] ?? '',
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      triggeredAt: DateTime.tryParse(json['triggeredAt'] ?? '') ??
          DateTime.now(),
    );
  }
}
