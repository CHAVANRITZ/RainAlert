
const Device = require("../models/Device");

// Register mobile app for Firebase push notifications
const registerDevice = async (req, res) => {
    try {
        const { deviceId, firebaseInstallationId } = req.body;

        if (!deviceId || !firebaseInstallationId) {
            return res.status(400).json({
                success: false,
                message: "Device ID and Firebase Installation ID are required"
            });
        }

        const device = await Device.findOneAndUpdate(
            { deviceId },
            {
                $set: {
                    firebaseInstallationId
                }
            },
            {
                new: true,
                runValidators: true
            }
        );

        if (!device) {
            return res.status(404).json({
                success: false,
                message: "RainAlert device not found"
            });
        }

        return res.status(200).json({
            success: true,
            message: "Firebase device registered successfully",
            data: {
                deviceId: device.deviceId,
                firebaseInstallationId: device.firebaseInstallationId
            }
        });
    } catch (error) {
        console.error("Device registration error:", error);

        return res.status(500).json({
            success: false,
            message: "Failed to register Firebase device"
        });
    }
};

module.exports = { registerDevice };
