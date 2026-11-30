
const express = require("express");
const router = express.Router();

const {
    getDashboardSummary,
    getRecentReadings
} = require("../controllers/dashboardController");

// Get dashboard summary
router.get("/summary", getDashboardSummary);

// Get recent sensor readings
router.get("/readings", getRecentReadings);

module.exports = router;
