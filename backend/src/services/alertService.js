
const Alert = require("../models/Alert");
const { sendPushNotification } = require("./pushNotificationService");

const generateRainAlert = async (deviceId, previousStatus, currentStatus) => {
    try {
        // No alert for the first reading or unchanged status.
        if (!previousStatus || previousStatus === currentStatus) {
            return null;
        }

        let alertType;
        let message;

        if (currentStatus === "raining") {
            alertType = "rain_started";
            message = "Rain has started!";
        } else if (currentStatus === "not_raining") {
            alertType = "rain_stopped";
            message = "Rain has stopped.";
        } else {
            return null;
        }

        // Save alert in MongoDB.
        const alert = await Alert.create({
            deviceId,
            alertType,
            message
        });

        console.log(`RainAlert notification generated: ${message}`);

        // Send push notification to the registered mobile app.
        await sendPushNotification({
            deviceId,
            title: "RainAlert",
            body: message
        });

        return alert;

    } catch (error) {
        console.error("Alert generation failed:", error.message);
        throw error;
    }
};

module.exports = { generateRainAlert };
