const ALLOWED_ORIGIN = "https://erfanforozanfar-commits.github.io";
const FIREBASE_API_KEY = "AIzaSyDW4G4MSoXBuyXLXA0nSA8jVjOEncdmkBJ0";
const ADMIN_UID = "dmSy451kaXNmoqlNnGplAEsHjFh1";

const FIREBASE_PROJECT_ID = "mafia-online-2b4d6";
function b64url(input) {
  const bytes = typeof input === "string" ? new TextEncoder().encode(input) : input;
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/=/g, "").replace(/\+/g, "-").replace(/\//g, "_");
}
async function googleAccessToken(env) {
  if (!env.FIREBASE_SERVICE_ACCOUNT_JSON) throw new Error("FIREBASE_SERVICE_ACCOUNT_JSON secret is missing.");
  const account = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT_JSON);
  const now = Math.floor(Date.now() / 1000);
  const unsigned = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" })) + "." + b64url(JSON.stringify({
    iss: account.client_email, scope: "https://www.googleapis.com/auth/datastore",
    aud: "https://oauth2.googleapis.com/token", iat: now, exp: now + 3600
  }));
  const pem = account.private_key.replace(/-----BEGIN PRIVATE KEY-----|-----END PRIVATE KEY-----|\s/g, "");
  const keyBytes = Uint8Array.from(atob(pem), ch => ch.charCodeAt(0));
  const key = await crypto.subtle.importKey("pkcs8", keyBytes, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(unsigned));
  const tokenResponse = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST", headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion: unsigned + "." + b64url(new Uint8Array(signature)) })
  });
  const tokenJson = await tokenResponse.json();
  if (!tokenResponse.ok || !tokenJson.access_token) throw new Error("Google service account token exchange failed.");
  return tokenJson.access_token;
}
async function adminFirestoreGet(accessToken, path) {
  const url = "https://firestore.googleapis.com/v1/projects/" + FIREBASE_PROJECT_ID + "/databases/(default)/documents/" + path;
  const response = await fetch(url, { headers: { authorization: "Bearer " + accessToken } });
  if (response.status === 404) return null;
  const data = await response.json();
  if (!response.ok) throw new Error(data.error?.message || "Firestore read failed.");
  return data;
}
async function redeemReferral(request, env, origin) {
  const authHeader = request.headers.get("Authorization") || "";
  const idToken = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!idToken) return response({ error: "ورود کاربر لازم است." }, 401, origin);
  const verify = await fetch("https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" + FIREBASE_API_KEY, {
    method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ idToken })
  });
  if (!verify.ok) return response({ error: "نشست کاربر معتبر نیست." }, 401, origin);
  const account = await verify.json();
  const user = account.users?.[0];
  if (!user?.localId) return response({ error: "حساب کاربری پیدا نشد." }, 401, origin);
  let input;
  try { input = await request.json(); } catch { return response({ error: "درخواست نامعتبر است." }, 400, origin); }
  const code = typeof input.code === "string" ? input.code.trim().toUpperCase() : "";
  if (!/^[A-Z0-9]{6,16}$/.test(code)) return response({ error: "کد معرف معتبر نیست." }, 400, origin);
  const accessToken = await googleAccessToken(env);
  const pair = await Promise.all([adminFirestoreGet(accessToken, "inviteCodes/" + code), adminFirestoreGet(accessToken, "users/" + user.localId)]);
  const codeDoc = pair[0], newUserDoc = pair[1];
  const inviterUid = codeDoc?.fields?.uid?.stringValue;
  if (!inviterUid) return response({ error: "کد معرف پیدا نشد." }, 404, origin);
  if (inviterUid === user.localId) return response({ error: "نمی‌توانید از کد دعوت خودتان استفاده کنید." }, 400, origin);
  if (!newUserDoc) return response({ error: "ابتدا پروفایل خود را تکمیل کنید." }, 409, origin);
  if (newUserDoc.fields?.referredByUid?.stringValue) return response({ error: "برای این حساب قبلاً کد معرف ثبت شده است." }, 409, origin);
  const inviterDoc = await adminFirestoreGet(accessToken, "users/" + inviterUid);
  if (!inviterDoc) return response({ error: "حساب معرف پیدا نشد." }, 404, origin);
  const configuredReward = Number.parseInt(env.REFERRAL_REWARD_COINS || "500", 10);
  const reward = Number.isFinite(configuredReward) ? Math.max(1, Math.min(10000, configuredReward)) : 500;
  const base = "https://firestore.googleapis.com/v1/projects/" + FIREBASE_PROJECT_ID + "/databases/(default)/documents";
  const commitResponse = await fetch(base + ":commit", {
    method: "POST", headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
    body: JSON.stringify({ writes: [
      {
        update: { name: base + "/users/" + user.localId, fields: { referredByCode: { stringValue: code }, referredByUid: { stringValue: inviterUid } } },
        updateMask: { fieldPaths: ["referredByCode", "referredByUid"] },
        updateTransforms: [{ fieldPath: "coins", increment: { integerValue: String(reward) } }],
        currentDocument: { exists: true }
      },
      {
        transform: { document: base + "/users/" + inviterUid, fieldTransforms: [{ fieldPath: "coins", increment: { integerValue: String(reward) } }] },
        currentDocument: { exists: true }
      },
      {
        update: { name: base + "/referralClaims/" + user.localId, fields: {
          newUserUid: { stringValue: user.localId }, inviterUid: { stringValue: inviterUid },
          code: { stringValue: code }, rewardCoins: { integerValue: String(reward) },
          createdAt: { timestampValue: new Date().toISOString() }
        } },
        currentDocument: { exists: false }
      }
    ] })
  });
  const commitJson = await commitResponse.json();
  if (!commitResponse.ok) {
    if (commitResponse.status === 409 || commitJson.error?.status === "FAILED_PRECONDITION" || commitJson.error?.status === "ALREADY_EXISTS") {
      return response({ error: "این دعوت قبلاً ثبت شده است." }, 409, origin);
    }
    throw new Error(commitJson.error?.message || "ثبت پاداش ناموفق بود.");
  }
  return response({
    success: true, rewardCoins: reward,
    newUserCoins: Number(newUserDoc.fields?.coins?.integerValue || 0) + reward,
    inviterCoins: Number(inviterDoc.fields?.coins?.integerValue || 0) + reward
  }, 200, origin);
}


function response(body, status, origin) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "access-control-allow-origin": origin || ALLOWED_ORIGIN,
      "access-control-allow-methods": "POST, OPTIONS",
      "access-control-allow-headers": "Authorization, Content-Type",
      "vary": "Origin",
      "cache-control": "no-store"
    }
  });
}

export default {
  async fetch(request, env) {
    const origin = request.headers.get("Origin") || "";
    if (origin && origin !== ALLOWED_ORIGIN) {
      return response({ error: "Origin not allowed." }, 403, ALLOWED_ORIGIN);
    }

    if (request.method === "OPTIONS") {
      return new Response(null, {
        status: 204,
        headers: {
          "access-control-allow-origin": ALLOWED_ORIGIN,
          "access-control-allow-methods": "POST, OPTIONS",
          "access-control-allow-headers": "Authorization, Content-Type",
          "access-control-max-age": "86400",
          "vary": "Origin"
        }
      });
    }

    const url = new URL(request.url);
    if (url.pathname === "/referral/redeem" && request.method === "POST") {
      try { return await redeemReferral(request, env, ALLOWED_ORIGIN); }
      catch (error) { return response({ error: error.message || "خطا در ثبت دعوت." }, 500, ALLOWED_ORIGIN); }
    }
    if (url.pathname !== "/generate-image" || request.method !== "POST") {
      return response({ error: "Not found." }, 404, ALLOWED_ORIGIN);
    }

    if (!env.OPENAI_API_KEY) {
      return response({ error: "Server secret OPENAI_API_KEY is missing." }, 500, ALLOWED_ORIGIN);
    }

    const authHeader = request.headers.get("Authorization") || "";
    const idToken = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
    if (!idToken) {
      return response({ error: "ورود مدیر لازم است." }, 401, ALLOWED_ORIGIN);
    }

    try {
      const verifyResponse = await fetch(
        `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${FIREBASE_API_KEY}`,
        {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({ idToken })
        }
      );
      if (!verifyResponse.ok) {
        return response({ error: "نشست ورود معتبر نیست؛ دوباره وارد پنل شوید." }, 401, ALLOWED_ORIGIN);
      }
      const account = await verifyResponse.json();
      if (!account.users || !account.users[0] || account.users[0].localId !== ADMIN_UID) {
        return response({ error: "فقط مدیر اصلی اجازه ساخت تصویر دارد." }, 403, ALLOWED_ORIGIN);
      }

      let input;
      try {
        input = await request.json();
      } catch {
        return response({ error: "درخواست نامعتبر است." }, 400, ALLOWED_ORIGIN);
      }

      const prompt = typeof input.prompt === "string" ? input.prompt.trim() : "";
      if (prompt.length < 5 || prompt.length > 1000) {
        return response({ error: "توضیح تصویر باید بین ۵ تا ۱۰۰۰ نویسه باشد." }, 400, ALLOWED_ORIGIN);
      }

      const imageResponse = await fetch("https://api.openai.com/v1/images/generations", {
        method: "POST",
        headers: {
          "authorization": `Bearer ${env.OPENAI_API_KEY}`,
          "content-type": "application/json"
        },
        body: JSON.stringify({
          model: "gpt-image-1",
          prompt,
          size: "1024x1024",
          quality: "low",
          n: 1
        })
      });

      const result = await imageResponse.json();
      if (!imageResponse.ok) {
        const message = result.error && result.error.message
          ? result.error.message
          : "ساخت تصویر ناموفق بود. وضعیت اعتبار و دسترسی API را بررسی کنید.";
        return response({ error: message }, imageResponse.status, ALLOWED_ORIGIN);
      }

      const image = result.data && result.data[0] ? result.data[0].b64_json : null;
      if (!image) {
        return response({ error: "تصویر از سرویس دریافت نشد." }, 502, ALLOWED_ORIGIN);
      }
      return response({ imageBase64: image, mimeType: "image/png" }, 200, ALLOWED_ORIGIN);
    } catch (error) {
      return response({ error: "خطای ارتباط با سرویس تصویرساز." }, 502, ALLOWED_ORIGIN);
    }
  }
};
