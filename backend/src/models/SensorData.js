
const mongoose = require("mongoose");

const sensorDataSchema = new mongoose.Schema(
    {
        deviceId: {
            type: String,
            required: true,
            trim: true
        },

        digitalValue: {
            type: Number,
            enum: [0, 1],
            required: true
        },

        analogValue: {
            type: Number,
            min: 0,
            max: 4095,
            default: null
        },

        rainStatus: {
            type: String,
            enum: ["raining", "not_raining"],
            required: true
        },

        recordedAt: {
            type: Date,
            default: Date.now
        }
    },
    {
        timestamps: true
    }
);

module.exports = mongoose.model("SensorData", sensorDataSchema);
