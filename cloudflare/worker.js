const ALLOWED_ORIGIN = "https://erfanforozanfar-commits.github.io";
const FIREBASE_API_KEY = "AIzaSyDW4G4MSoXBuyXLXA0nSA8jVjOEncdmkBJ0";
const ADMIN_UID = "dmSy451kaXNmoqlNnGplAEsHjFh1";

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
