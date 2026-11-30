
const Device = require("../models/Device");
const SensorData = require("../models/SensorData");
const { generateRainAlert } = require("../services/alertService");

// Receive sensor readings from ESP32
const receiveSensorData = async (req, res) => {
    try {
        const {
            deviceId,
            digitalValue,
            analogValue,
            rainStatus
        } = req.body;

        // Validate required fields
        if (!deviceId || digitalValue === undefined || !rainStatus) {
            return res.status(400).json({
                success: false,
                message: "deviceId, digitalValue and rainStatus are required"
            });
        }

        if (![0, 1].includes(Number(digitalValue))) {
            return res.status(400).json({
                success: false,
                message: "digitalValue must be 0 or 1"
            });
        }

        if (!["raining", "not_raining"].includes(rainStatus)) {
            return res.status(400).json({
                success: false,
                message: "Invalid rainStatus"
            });
        }

        if (
            analogValue !== undefined &&
            analogValue !== null &&
            (!Number.isInteger(Number(analogValue)) ||
                Number(analogValue) < 0 ||
                Number(analogValue) > 4095)
        ) {
            return res.status(400).json({
                success: false,
                message: "analogValue must be between 0 and 4095"
            });
        }

        // Find or register device
        let device = await Device.findOne({ deviceId });

        if (!device) {
            device = await Device.create({
                deviceId,
                status: "online",
                wifiStatus: "connected",
                lastSeen: new Date()
            });
        } else {
            device.status = "online";
            device.wifiStatus = "connected";
            device.lastSeen = new Date();
            await device.save();
        }

        // Get previous rain status
        const previousReading = await SensorData.findOne({ deviceId })
            .sort({ recordedAt: -1 });

        const previousStatus = previousReading
            ? previousReading.rainStatus
            : null;

        // Save new sensor reading
        const sensorData = await SensorData.create({
            deviceId,
            digitalValue: Number(digitalValue),
            analogValue: analogValue ?? null,
            rainStatus
        });

        // Generate alert when rain status changes
        const alert = await generateRainAlert(
            deviceId,
            previousStatus,
            rainStatus
        );

        return res.status(201).json({
            success: true,
            message: "Sensor data received successfully",
            data: {
                sensorData,
                alert
            }
        });

    } catch (error) {
        console.error("Sensor data error:", error.message);

        return res.status(500).json({
            success: false,
            message: "Failed to process sensor data",
            error: error.message
        });
    }
};

module.exports = { receiveSensorData };
