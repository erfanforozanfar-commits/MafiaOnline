# Mafia Online: Cloud profile and referral setup

## 1) Publish Firestore rules
Open Firebase Console > Firestore Database > Rules. Replace the rules with the contents of `firestore.rules` in the repository and click Publish.

These rules keep phone, email and birth date private to the account owner. Other signed-in users can read only `publicProfiles/{uid}`. Client apps cannot change coin balances or referral claims.

## 2) Publish Storage rules
Open Firebase Console > Storage > Rules. Replace the rules with the contents of `storage.rules` and click Publish.

Profile images are stored at `avatars/{uid}.jpg`. Only the owner can upload or replace their own image; signed-in players can read profile images.

## 3) Create a service account for the referral worker
The referral worker must use a server credential. Never put this JSON key in the Android app, a public GitHub file, or a chat message.

1. Open Google Cloud Console and select Firebase project `mafia-online-2b4d6`.
2. Go to IAM & Admin > Service Accounts and create a service account named `mafia-referral-worker`.
3. Grant it the **Cloud Datastore User** role (Firestore read/write access).
4. Open the service account's Keys tab, create a JSON key, and download it securely.

## 4) Add the service account to Cloudflare Worker
1. Open Cloudflare Dashboard > Workers & Pages > `mafia-online-ai` > Settings > Variables and Secrets.
2. Add a **Secret** named `FIREBASE_SERVICE_ACCOUNT_JSON`.
3. Paste the entire contents of the downloaded service-account JSON file as its value, then save.
4. Add a plain-text variable named `REFERRAL_REWARD_COINS` with value `500` (the default reward for each of the two users).
5. Open the Worker editor, replace its code with the current `cloudflare/worker.js` from this repository, then Save and Deploy.

The worker endpoint is `POST /referral/redeem`. It validates the Firebase ID token, verifies the invite code, and uses one atomic Firestore commit with a create-only claim document so the inviter and new user each receive the reward only once.

## 5) Important
Do not share or commit the service-account JSON key. If it is ever exposed, revoke that key in Google Cloud Console and create a new one.
