
const Alert = require("../models/Alert");

// Get all alerts
const getAlerts = async (req, res) => {
    try {
        const alerts = await Alert.find()
            .sort({ triggeredAt: -1 });

        return res.status(200).json({
            success: true,
            count: alerts.length,
            data: alerts
        });
    } catch (error) {
        console.error("Get alerts error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to fetch alerts"
        });
    }
};

// Mark one alert as read
const markAlertAsRead = async (req, res) => {
    try {
        const alert = await Alert.findByIdAndUpdate(
            req.params.id,
            { isRead: true },
            { new: true }
        );

        if (!alert) {
            return res.status(404).json({
                success: false,
                message: "Alert not found"
            });
        }

        return res.status(200).json({
            success: true,
            message: "Alert marked as read",
            data: alert
        });
    } catch (error) {
        console.error("Mark alert error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to update alert"
        });
    }
};

// Mark all alerts as read
const markAllAlertsAsRead = async (req, res) => {
    try {
        const result = await Alert.updateMany(
            { isRead: false },
            { isRead: true }
        );

        return res.status(200).json({
            success: true,
            message: "All alerts marked as read",
            updatedCount: result.modifiedCount
        });
    } catch (error) {
        console.error("Mark all alerts error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to update alerts"
        });
    }
};

module.exports = {
    getAlerts,
    markAlertAsRead,
    markAllAlertsAsRead
};
