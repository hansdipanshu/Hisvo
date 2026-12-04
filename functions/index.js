const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

function normalizePhone(phone) {
  if (!phone) return "";
  let digits = String(phone).replace(/\D/g, "");
  if (digits.length === 10) digits = `91${digits}`;
  return `+${digits}`;
}

exports.resetHisvoPassword = functions.https.onCall(async (data, context) => {
  const userId = (data.userId || "").toString().trim().toLowerCase();
  const newPassword = (data.newPassword || "").toString();
  const phoneIdToken = (data.phoneIdToken || "").toString();

  if (!userId || !newPassword || !phoneIdToken) {
    throw new functions.https.HttpsError("invalid-argument", "Missing required fields.");
  }
  if (newPassword.length < 6) {
    throw new functions.https.HttpsError("invalid-argument", "Password must be at least 6 characters.");
  }

  let decoded;
  try {
    decoded = await admin.auth().verifyIdToken(phoneIdToken);
  } catch (e) {
    throw new functions.https.HttpsError("permission-denied", "Invalid phone verification.");
  }

  const tokenPhone = normalizePhone(decoded.phone_number);
  if (!tokenPhone) {
    throw new functions.https.HttpsError("permission-denied", "Phone number missing from token.");
  }

  const snap = await admin.database().ref(`usernames/${userId}`).get();
  if (!snap.exists()) {
    throw new functions.https.HttpsError("not-found", "User ID not found.");
  }

  const profile = snap.val();
  const storedPhone = normalizePhone(profile.phone);
  if (tokenPhone !== storedPhone) {
    throw new functions.https.HttpsError("permission-denied", "Phone does not match this User ID.");
  }

  const uid = profile.uid;
  if (!uid) {
    throw new functions.https.HttpsError("failed-precondition", "Account profile incomplete.");
  }

  await admin.auth().updateUser(uid, { password: newPassword });
  return { ok: true };
});

const GSTIN_RE = /^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$/;

/**
 * Proxies FinAGG GSP SEARCHGSTIN so the x-api-key stays server-side.
 *
 * Configure: firebase functions:config:set finagg.gst_api_key="YOUR_KEY"
 * Optional:  finagg.gst_sandbox="true"
 */
exports.searchGstin = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Sign in required.");
  }

  const gstin = (data.gstin || "").toString().trim().toUpperCase();
  if (!GSTIN_RE.test(gstin)) {
    throw new functions.https.HttpsError("invalid-argument", "Invalid GSTIN format.");
  }

  const cfg = functions.config().finagg || {};
  const apiKey = process.env.FINAGG_GST_API_KEY || cfg.gst_api_key;
  if (!apiKey) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      "GST API key not configured on Cloud Functions.",
    );
  }

  const sandboxFlag = process.env.FINAGG_GST_SANDBOX ?? cfg.gst_sandbox ?? "true";
  const host = sandboxFlag === "true" ? "https://sandbox-gsp.finagg.in" : "https://gsp.finagg.in";
  const url =
    `${host}/basic/gstn/fin-v1/commonapi/v1.1/search` +
    `?action=SEARCHGSTIN&gstin=${encodeURIComponent(gstin)}`;

  let response;
  try {
    response = await fetch(url, {
      headers: { "x-api-key": apiKey },
    });
  } catch (e) {
    throw new functions.https.HttpsError("unavailable", "GST service unreachable.");
  }

  const text = await response.text();
  let body;
  try {
    body = JSON.parse(text);
  } catch (e) {
    throw new functions.https.HttpsError("internal", "Invalid GST service response.");
  }

  if (!response.ok) {
    const msg = body?.error?.message || body?.status_desc || "GST search failed.";
    throw new functions.https.HttpsError("internal", msg);
  }

  return body;
});