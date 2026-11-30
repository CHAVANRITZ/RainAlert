
const express = require("express");
const router = express.Router();

const { receiveSensorData } = require("../controllers/sensorController");

// Receive rain sensor readings
router.post("/", receiveSensorData);

module.exports = router;
