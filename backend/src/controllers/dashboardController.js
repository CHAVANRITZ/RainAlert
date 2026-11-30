
const Device = require("../models/Device");
const SensorData = require("../models/SensorData");
const Alert = require("../models/Alert");

// Get dashboard summary
const getDashboardSummary = async (req, res) => {
    try {
        const deviceId = req.query.deviceId || "RAIN-ESP32-001";

        let device = await Device.findOne({ deviceId });

if (device) {
    const lastSeenTime = device.lastSeen
        ? new Date(device.lastSeen).getTime()
        : 0;

    const currentTime = Date.now();

    const isOnline = currentTime - lastSeenTime <= 30000;

    device.status = isOnline ? "online" : "offline";

    if (!isOnline) {
        device.wifiStatus = "disconnected";
    }

    await device.save();
}

        const latestReading = await SensorData.findOne({ deviceId })
            .sort({ recordedAt: -1 });

        const totalReadings = await SensorData.countDocuments({ deviceId });

        const totalAlerts = await Alert.countDocuments({ deviceId });

        const unreadAlerts = await Alert.countDocuments({
            deviceId,
            isRead: false
        });

        return res.status(200).json({
            success: true,
            data: {
                device,
                currentRainStatus: latestReading
                    ? latestReading.rainStatus
                    : "unknown",
                latestReading,
                totalReadings,
                totalAlerts,
                unreadAlerts
            }
        });
    } catch (error) {
        console.error("Dashboard summary error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to fetch dashboard summary"
        });
    }
};

// Get recent sensor readings
const getRecentReadings = async (req, res) => {
    try {
        const deviceId = req.query.deviceId || "RAIN-ESP32-001";
        const limit = Math.min(
            Math.max(parseInt(req.query.limit) || 10, 1),
            100
        );

        const readings = await SensorData.find({ deviceId })
            .sort({ recordedAt: -1 })
            .limit(limit);

        return res.status(200).json({
            success: true,
            count: readings.length,
            data: readings
        });
    } catch (error) {
        console.error("Recent readings error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to fetch sensor readings"
        });
    }
};

module.exports = {
    getDashboardSummary,
    getRecentReadings
};
