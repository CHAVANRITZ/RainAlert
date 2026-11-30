
const express = require("express");
const router = express.Router();

const {
    getAlerts,
    markAlertAsRead,
    markAllAlertsAsRead
} = require("../controllers/alertController");

// Get all alerts
router.get("/", getAlerts);

// Mark all alerts as read
router.patch("/read-all", markAllAlertsAsRead);

// Mark a specific alert as read
router.patch("/:id/read", markAlertAsRead);

module.exports = router;
