
const mongoose = require("mongoose");

const deviceSchema = new mongoose.Schema(
    {
        deviceId: {
            type: String,
            required: true,
            unique: true,
            trim: true
        },

        deviceName: {
            type: String,
            default: "RainAlert ESP32"
        },

        deviceType: {
            type: String,
            default: "ESP32"
        },

        // Firebase Installation ID for push notifications.
        firebaseInstallationId: {
            type: String,
            default: null,
            trim: true
        },

        status: {
            type: String,
            enum: ["online", "offline"],
            default: "offline"
        },

        wifiStatus: {
            type: String,
            enum: ["connected", "disconnected"],
            default: "disconnected"
        },

        lastSeen: {
            type: Date,
            default: null
        },

        isActive: {
            type: Boolean,
            default: true
        }
    },
    {
        timestamps: true
    }
);

module.exports = mongoose.model("Device", deviceSchema);
