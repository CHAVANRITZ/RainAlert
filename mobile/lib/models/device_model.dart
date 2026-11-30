
class DeviceModel {
  final String deviceId;
  final String deviceName;
  final String deviceType;
  final String status;
  final String wifiStatus;
  final DateTime? lastSeen;
  final bool isActive;

  DeviceModel({
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    required this.status,
    required this.wifiStatus,
    this.lastSeen,
    required this.isActive,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      deviceId: json['deviceId'] ?? '',
      deviceName: json['deviceName'] ?? 'RainAlert ESP32',
      deviceType: json['deviceType'] ?? 'ESP32',
      status: json['status'] ?? 'offline',
      wifiStatus: json['wifiStatus'] ?? 'disconnected',
      lastSeen: json['lastSeen'] != null
          ? DateTime.tryParse(json['lastSeen'])
          : null,
      isActive: json['isActive'] ?? true,
    );
  }
}
