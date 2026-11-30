
const express = require("express");
const router = express.Router();

const { registerDevice } = require("../controllers/deviceController");

// Register mobile app for Firebase notifications
router.post("/register", registerDevice);

module.exports = router;
