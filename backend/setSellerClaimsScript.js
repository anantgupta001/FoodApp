// backend/setSellerClaimsScript.js
const admin = require('firebase-admin');
const path = require('path');
const readline = require('readline');
require('dotenv').config(); // Load environment variables from .env

// Initialize Firebase Admin SDK using the service account key from environment variable
const serviceAccountString = process.env.FIREBASE_SERVICE_ACCOUNT_KEY;

if (!serviceAccountString) {
  console.error("FIREBASE_SERVICE_ACCOUNT_KEY environment variable is not set.");
  process.exit(1);
}

let serviceAccount;
try {
  serviceAccount = JSON.parse(serviceAccountString);
} catch (e) {
  console.error("Error parsing FIREBASE_SERVICE_ACCOUNT_KEY: Invalid JSON string.", e);
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout
});

function askQuestion(query) {
  return new Promise(resolve => rl.question(query, resolve));
}

async function setClaims() {
  try {
    console.log("Setting custom claims for a seller user.");
    const uid = await askQuestion("Enter the UID of the seller user: ");
    const vendorId = await askQuestion("Enter the Vendor ID for this seller (e.g., demo_vendor_1): ");

    if (!uid || !vendorId) {
      console.error("UID and Vendor ID cannot be empty. Please try again.");
      rl.close();
      return;
    }

    await admin.auth().setCustomUserClaims(uid, { role: "seller", vendorId: vendorId });
    console.log(`Successfully set custom claims for user ${uid}: { "role": "seller", "vendorId": "${vendorId}" }`);

    // Verify the claims (optional)
    const user = await admin.auth().getUser(uid);
    console.log("Verified claims:", user.customClaims);

  } catch (error) {
    console.error("Error setting custom claims:", error);
  } finally {
    rl.close();
  }
}

setClaims();