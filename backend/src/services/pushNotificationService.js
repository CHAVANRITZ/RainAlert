
const Device = require("../models/Device");
const messaging = require("../config/firebase");

// Send a push notification to the registered Android app.
const sendPushNotification = async ({ deviceId, title, body }) => {
    try {
        // Find the registered RainAlert device.
        const device = await Device.findOne({
            deviceId,
            isActive: true
        });

        if (!device || !device.firebaseInstallationId) {
            console.log("No registered Firebase installation found.");
            return null;
        }

        // Send notification using Firebase Installation ID.
        const message = {
            fid: device.firebaseInstallationId,
            notification: {
                title,
                body
            },
            android: {
                priority: "high"
            }
        };

        const response = await messaging.send(message);

        console.log("Push notification sent successfully:", response);

        return response;

    } catch (error) {
        console.error("Push notification failed:", error.message);
        return null;
    }
};

module.exports = { sendPushNotification };
