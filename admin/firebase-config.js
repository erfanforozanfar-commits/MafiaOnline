// مقادیر این فایل را از Firebase Console > Project settings > Your apps > Web app بردارید.
// این فایل فقط شامل تنظیمات عمومی Firebase است؛ هرگز کلید Service Account را اینجا قرار ندهید.
export const firebaseConfig = {
  apiKey: "PASTE_WEB_API_KEY_HERE",
  authDomain: "mafia-online.firebaseapp.com",
  projectId: "mafia-online",
  storageBucket: "mafia-online.firebasestorage.app",
  messagingSenderId: "PASTE_MESSAGING_SENDER_ID_HERE",
  appId: "PASTE_WEB_APP_ID_HERE"
};

// دفاع تکمیلی در رابط کاربری؛ کنترل اصلی دسترسی در Firestore Rules انجام می‌شود.
export const ADMIN_UID = "dmSy451kaXNmoqlNnGplAEsHjFh1";
