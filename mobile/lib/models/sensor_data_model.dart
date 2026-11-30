
class SensorDataModel {
  final String deviceId;
  final int digitalValue;
  final int? analogValue;
  final String rainStatus;
  final DateTime recordedAt;

  SensorDataModel({
    required this.deviceId,
    required this.digitalValue,
    this.analogValue,
    required this.rainStatus,
    required this.recordedAt,
  });

  factory SensorDataModel.fromJson(Map<String, dynamic> json) {
    return SensorDataModel(
      deviceId: json['deviceId'] ?? '',
      digitalValue: json['digitalValue'] ?? 0,
      analogValue: json['analogValue'],
      rainStatus: json['rainStatus'] ?? 'unknown',
      recordedAt: DateTime.tryParse(json['recordedAt'] ?? '') ??
          DateTime.now(),
    );
  }
}
