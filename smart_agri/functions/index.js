const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.checkMoistureLevel = functions
    .region('asia-southeast1')
    .database.ref("/")
    .onUpdate(async (change, context) => {
        const afterData = change.after.val();
        const beforeData = change.before.val();

        if (afterData && typeof afterData.moisture !== 'undefined') {
            const currentMoisture = afterData.moisture;
            const previousMoisture = beforeData ? beforeData.moisture : null;

            // Trigger alert when moisture goes under 30%
            const THRESHOLD = 30.0;

            if (currentMoisture <= THRESHOLD && (previousMoisture === null || previousMoisture > THRESHOLD)) {
                console.log(`Moisture dropped below threshold: ${currentMoisture}%`);

                // Fetch all user tokens from Firestore to send the push
                const usersSnapshot = await admin.firestore().collection("users").get();
                const tokens = [];

                usersSnapshot.forEach((doc) => {
                    const data = doc.data();
                    if (data.fcmToken) {
                        tokens.push(data.fcmToken);
                    }
                });

                if (tokens.length > 0) {
                    const payload = {
                        notification: {
                            title: "🚨 Low Moisture Alert!",
                            body: `Soil moisture dropped to ${currentMoisture}%. Please turn on the pump!`,
                        },
                        tokens: tokens, // Requires admin.messaging().sendMulticast
                    };

                    try {
                        const response = await admin.messaging().sendMulticast(payload);
                        console.log(`Successfully sent ${response.successCount} messages.`);
                    } catch (error) {
                        console.error("Error sending notifications:", error);
                    }
                } else {
                    console.log("No user devices available for notification.");
                }
            }
        }
        return null;
    });
