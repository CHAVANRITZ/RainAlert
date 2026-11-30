
const path = require("path");

const { initializeApp, cert } = require("firebase-admin/app");
const { getMessaging } = require("firebase-admin/messaging");

// Load Firebase service account credentials.
const serviceAccount = require(
    path.join(__dirname, "../../config/serviceAccountKey.json")
);

// Initialize Firebase Admin.
const firebaseApp = initializeApp({
    credential: cert(serviceAccount)
});

// Get Firebase Cloud Messaging service.
const messaging = getMessaging(firebaseApp);

console.log("Firebase Admin initialized successfully");

module.exports = messaging;
