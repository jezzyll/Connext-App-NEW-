/**
 * One-time script: grants admin custom claim to jazeelav102@gmail.com
 * and ensures their Firestore role field is set to "admin".
 *
 * Prerequisites:
 *   npm install firebase-admin
 *
 * Usage:
 *   1. Download your service account key from:
 *      Firebase Console → Project Settings → Service Accounts → Generate new private key
 *   2. Save it as: scripts/serviceAccountKey.json
 *   3. Run: node scripts/set_admin_claim.js
 */

const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const ADMIN_EMAIL = 'jazeelav102@gmail.com';

async function grantAdmin() {
  // 1. Look up the user by email
  const userRecord = await admin.auth().getUserByEmail(ADMIN_EMAIL);
  const uid = userRecord.uid;
  console.log(`Found user: ${uid} (${ADMIN_EMAIL})`);

  // 2. Set custom claim { admin: true }
  await admin.auth().setCustomUserClaims(uid, { admin: true });
  console.log(`✅ Custom claim set: { admin: true }`);

  // 3. Ensure Firestore role field is also "admin"
  const db = admin.firestore();
  await db.collection('users').doc(uid).set(
    { role: 'admin' },
    { merge: true },  // additive – does not overwrite other fields
  );
  console.log(`✅ Firestore users/${uid}.role = "admin"`);

  console.log('\nDone. Ask jazeelav102@gmail.com to sign out and sign back in.');
  process.exit(0);
}

grantAdmin().catch((err) => {
  console.error('Error:', err);
  process.exit(1);
});
