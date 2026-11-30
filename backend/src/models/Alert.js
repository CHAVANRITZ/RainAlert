
const mongoose = require("mongoose");

const alertSchema = new mongoose.Schema(
    {
        deviceId: {
            type: String,
            required: true,
            trim: true
        },

        alertType: {
            type: String,
            enum: ["rain_started", "rain_stopped"],
            required: true
        },

        message: {
            type: String,
            required: true
        },

        isRead: {
            type: Boolean,
            default: false
        },

        triggeredAt: {
            type: Date,
            default: Date.now
        }
    },
    {
        timestamps: true
    }
);

module.exports = mongoose.model("Alert", alertSchema);
