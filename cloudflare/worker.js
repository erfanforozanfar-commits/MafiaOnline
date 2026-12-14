// Mafia Online Worker — deployed through GitHub Actions.
const ALLOWED_ORIGIN = "https://erfanforozanfar-commits.github.io";
const ADMIN_UID = "dmSy451kaXNmoqlNnGplAEsHjFh1";

const FIREBASE_PROJECT_ID = "mafia-online-2b4d6";
function firebaseApiKey(env) {
  const key = env?.FIREBASE_API_KEY;
  if (!key) throw new Error("FIREBASE_API_KEY secret is missing.");
  return key;
}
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
async function getPublicAppSettings(accessToken) {
  const doc = await adminFirestoreGet(accessToken, "publicSettings/app");
  const fields = doc?.fields || {};
  const readBool = (key, fallback = true) => fields[key]?.booleanValue ?? fallback;
  return { appEnabled: readBool("appEnabled"), roomsEnabled: readBool("roomsEnabled"),
    allowRoomCreation: readBool("allowRoomCreation"), allowRoomJoining: readBool("allowRoomJoining") };
}
async function redeemReferral(request, env, origin) {
  const authHeader = request.headers.get("Authorization") || "";
  const idToken = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!idToken) return response({ error: "ورود کاربر لازم است." }, 401, origin);
  const verify = await fetch("https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" + firebaseApiKey(env), {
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
  const rewardSettings = await adminFirestoreGet(accessToken, "publicSettings/app");
  const fallbackReward = Number.parseInt(env.REFERRAL_REWARD_COINS || "500", 10);
  const safeFallback = Number.isFinite(fallbackReward) ? Math.max(1, Math.min(10000, fallbackReward)) : 500;
  const inviterSetting = Number.parseInt(rewardSettings?.fields?.referralInviterRewardCoins?.integerValue || String(safeFallback), 10);
  const newUserSetting = Number.parseInt(rewardSettings?.fields?.referralNewUserRewardCoins?.integerValue || String(safeFallback), 10);
  const inviterReward = Number.isFinite(inviterSetting) ? Math.max(1, Math.min(10000, inviterSetting)) : safeFallback;
  const newUserReward = Number.isFinite(newUserSetting) ? Math.max(1, Math.min(10000, newUserSetting)) : safeFallback;
  const base = "https://firestore.googleapis.com/v1/projects/" + FIREBASE_PROJECT_ID + "/databases/(default)/documents";
  const commitResponse = await fetch(base + ":commit", {
    method: "POST", headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
    body: JSON.stringify({ writes: [
      {
        update: { name: base + "/users/" + user.localId, fields: { referredByCode: { stringValue: code }, referredByUid: { stringValue: inviterUid } } },
        updateMask: { fieldPaths: ["referredByCode", "referredByUid"] },
        updateTransforms: [{ fieldPath: "coins", increment: { integerValue: String(newUserReward) } }],
        currentDocument: { exists: true }
      },
      {
        transform: { document: base + "/users/" + inviterUid, fieldTransforms: [{ fieldPath: "coins", increment: { integerValue: String(inviterReward) } }] },
        currentDocument: { exists: true }
      },
      {
        update: { name: base + "/referralClaims/" + user.localId, fields: {
          newUserUid: { stringValue: user.localId }, inviterUid: { stringValue: inviterUid },
          code: { stringValue: code }, rewardCoins: { integerValue: String(newUserReward) },
          newUserRewardCoins: { integerValue: String(newUserReward) }, inviterRewardCoins: { integerValue: String(inviterReward) },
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
    success: true, rewardCoins: newUserReward, newUserRewardCoins: newUserReward, inviterRewardCoins: inviterReward,
    newUserCoins: Number(newUserDoc.fields?.coins?.integerValue || 0) + newUserReward,
    inviterCoins: Number(inviterDoc.fields?.coins?.integerValue || 0) + inviterReward
  }, 200, origin);
}


async function authenticatedUid(request, env) {
  const authHeader = request.headers.get("Authorization") || "";
  const idToken = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!idToken) throw Object.assign(new Error("برای استفاده از اتاق‌ها ابتدا وارد حساب شوید."), { status: 401 });
  const verify = await fetch("https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" + firebaseApiKey(env), {
    method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ idToken })
  });
  if (!verify.ok) throw Object.assign(new Error("نشست کاربر معتبر نیست؛ دوباره وارد شوید."), { status: 401 });
  const data = await verify.json();
  const uid = data.users?.[0]?.localId;
  if (!uid) throw Object.assign(new Error("حساب کاربری پیدا نشد."), { status: 401 });
  return uid;
}

function roomValue(fields, key, fallback = "") {
  const item = fields?.[key];
  if (item?.stringValue !== undefined) return item.stringValue;
  if (item?.integerValue !== undefined) return Number(item.integerValue);
  if (item?.booleanValue !== undefined) return item.booleanValue;
  if (item?.arrayValue) return (item.arrayValue.values || []).map(v => v.stringValue || "");
  return fallback;
}

function roomJson(doc) {
  const f = doc.fields || {};
  return {
    id: doc.name.split("/").pop(),
    name: roomValue(f, "name"),
    hostUid: roomValue(f, "hostUid"),
    hostNickname: roomValue(f, "hostNickname", "بازیکن"),
    capacity: roomValue(f, "capacity", 10),
    players: roomValue(f, "players", []),
    playerCount: roomValue(f, "playerCount", 0),
    status: roomValue(f, "status", "waiting"),
    createdAt: f.createdAt?.timestampValue || ""
  };
}

async function roomsApi(request, env, origin, url) {
  const uid = await authenticatedUid(request, env);
  const accessToken = await googleAccessToken(env);
  const controls = await getPublicAppSettings(accessToken);
  if (!controls.appEnabled) throw Object.assign(new Error("برنامه موقتاً غیرفعال است."), { status: 503 });
  if (!controls.roomsEnabled) throw Object.assign(new Error("اتاق‌های بازی در حال حاضر غیرفعال هستند."), { status: 403 });
  const base = "https://firestore.googleapis.com/v1/projects/" + FIREBASE_PROJECT_ID + "/databases/(default)/documents";
  const method = request.method;
  const pathParts = url.pathname.split("/").filter(Boolean);
  if (method === "GET" && pathParts.length === 1) {
    const responseList = await fetch(base + "/gameRooms?pageSize=100", { headers: { authorization: "Bearer " + accessToken } });
    const data = await responseList.json();
    if (!responseList.ok) throw new Error(data.error?.message || "دریافت اتاق‌ها ناموفق بود.");
    const rooms = (data.documents || []).map(roomJson).filter(room =>
      room.status === "waiting" || (room.status === "active" && room.players.includes(uid))
    );
    return response({ rooms }, 200, origin);
  }

  // A player's private game view. Role assignments are never returned as a collection.
  if (method === "GET" && pathParts.length === 2 && url.searchParams.get("action") === "state") {
    const roomId = pathParts[1].toUpperCase();
    if (!/^[A-Z0-9]{6,16}$/.test(roomId)) throw Object.assign(new Error("شناسه اتاق معتبر نیست."), { status: 400 });
    const roomDoc = await adminFirestoreGet(accessToken, "gameRooms/" + roomId);
    if (!roomDoc) throw Object.assign(new Error("اتاق پیدا نشد."), { status: 404 });
    const room = roomJson(roomDoc);
    if (!room.players.includes(uid)) throw Object.assign(new Error("فقط اعضای اتاق می‌توانند وضعیت بازی را ببینند."), { status: 403 });
    if (room.status !== "active") throw Object.assign(new Error("بازی هنوز شروع نشده است."), { status: 409 });
    const gameDoc = await adminFirestoreGet(accessToken, "gameSessions/" + roomId);
    if (!gameDoc) throw Object.assign(new Error("اطلاعات بازی پیدا نشد."), { status: 404 });
    const gameFields = gameDoc.fields || {};
    const roleFields = gameFields.roleAssignments?.mapValue?.fields || {};
    const ownRole = roleFields[uid]?.stringValue || "";
    if (!ownRole) throw Object.assign(new Error("نقش بازیکن در این بازی ثبت نشده است."), { status: 403 });
    return response({
      success: true, roomId, status: roomValue(gameFields, "status", "active"),
      phase: roomValue(gameFields, "phase", "night"), round: roomValue(gameFields, "round", 1),
      phaseDeadline: gameFields.phaseDeadline?.timestampValue || "",
      ownRole, isHost: room.hostUid === uid, playerCount: room.players.length,
      players: room.players,
      alivePlayers: room.players.filter(player => !(gameFields.eliminated?.arrayValue?.values || []).some(value => value.stringValue === player)),
      eliminated: (gameFields.eliminated?.arrayValue?.values || []).map(value => value.stringValue),
      ownActionSubmitted: !!gameFields.actions?.mapValue?.fields?.[(roomValue(gameFields, "phase", "night") === "voting" ? "vote_" : "night_") + roomValue(gameFields, "round", 1)]?.mapValue?.fields?.[uid],
      privateResult: gameFields.privateResults?.mapValue?.fields?.[uid]?.stringValue || "",
      lastNightResult: roomValue(gameFields, "lastNightResult", ""),
      lastVoteResult: roomValue(gameFields, "lastVoteResult", "")
    }, 200, origin);
  }

  if (method === "POST" && pathParts.length === 1) {
    if (!controls.allowRoomCreation) throw Object.assign(new Error("ساخت اتاق جدید توسط مدیر غیرفعال شده است."), { status: 403 });
    let input;
    try { input = await request.json(); } catch { throw Object.assign(new Error("اطلاعات اتاق نامعتبر است."), { status: 400 }); }
    const name = typeof input.name === "string" ? input.name.trim().slice(0, 32) : "";
    const capacity = Number(input.capacity);
    if (!name || ![8, 10, 12, 16, 20].includes(capacity)) {
      throw Object.assign(new Error("نام اتاق و ظرفیت معتبر وارد کنید."), { status: 400 });
    }
    const userDoc = await adminFirestoreGet(accessToken, "users/" + uid);
    const nickname = userDoc?.fields?.nickname?.stringValue || "بازیکن";
    const id = crypto.randomUUID().replace(/-/g, "").slice(0, 10).toUpperCase();
    const now = new Date().toISOString();
    const fields = {
      name: { stringValue: name }, hostUid: { stringValue: uid },
      hostNickname: { stringValue: nickname }, capacity: { integerValue: String(capacity) },
      players: { arrayValue: { values: [{ stringValue: uid }] } },
      playerCount: { integerValue: "1" }, status: { stringValue: "waiting" },
      createdAt: { timestampValue: now }, updatedAt: { timestampValue: now }
    };
    const write = await fetch(base + ":commit", {
      method: "POST", headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
      body: JSON.stringify({ writes: [{ update: { name: base + "/gameRooms/" + id, fields }, currentDocument: { exists: false } }] })
    });
    const result = await write.json();
    if (!write.ok) throw new Error(result.error?.message || "ساخت اتاق ناموفق بود.");
    return response({ success: true, room: { id, name, hostUid: uid, hostNickname: nickname, capacity, players: [uid], playerCount: 1, status: "waiting", createdAt: now } }, 201, origin);
  }

  // Server-authoritative Mafia round actions and phase transitions.
  if (pathParts.length === 2 && method === "POST" && ["submit", "advance"].includes(url.searchParams.get("action"))) {
    const roomId = pathParts[1].toUpperCase();
    if (!/^[A-Z0-9]{6,16}$/.test(roomId)) throw Object.assign(new Error("شناسه اتاق معتبر نیست."), { status: 400 });
    const roomDoc = await adminFirestoreGet(accessToken, "gameRooms/" + roomId);
    if (!roomDoc) throw Object.assign(new Error("اتاق پیدا نشد."), { status: 404 });
    const room = roomJson(roomDoc);
    if (!room.players.includes(uid)) throw Object.assign(new Error("فقط اعضای اتاق می‌توانند در بازی اقدام کنند."), { status: 403 });
    if (room.status !== "active") throw Object.assign(new Error("بازی فعال نیست."), { status: 409 });
    const gameDoc = await adminFirestoreGet(accessToken, "gameSessions/" + roomId);
    if (!gameDoc) throw Object.assign(new Error("اطلاعات بازی پیدا نشد."), { status: 404 });
    const gf = gameDoc.fields || {};
    const phase = roomValue(gf, "phase", "night");
    const round = roomValue(gf, "round", 1);
    const gameStatus = roomValue(gf, "status", "active");
    if (gameStatus !== "active") throw Object.assign(new Error("این بازی به پایان رسیده است."), { status: 409 });
    const roleMap = gf.roleAssignments?.mapValue?.fields || {};
    const roles = Object.fromEntries(Object.entries(roleMap).map(([player, value]) => [player, value.stringValue || "شهروند"]));
    const eliminated = gf.eliminated?.arrayValue?.values?.map(value => value.stringValue) || [];
    const alive = room.players.filter(player => !eliminated.includes(player));
    const baseGame = base + "/gameSessions/" + roomId;
    const now = new Date().toISOString();
    const commit = async (writes) => {
      const result = await fetch(base + ":commit", { method: "POST",
        headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
        body: JSON.stringify({ writes }) });
      const json = await result.json();
      if (!result.ok) throw Object.assign(new Error(json.error?.message || "وضعیت بازی هم‌زمان تغییر کرده؛ دوباره تازه‌سازی کنید."), { status: 409 });
      return json;
    };
    if (url.searchParams.get("action") === "submit") {
      let input;
      try { input = await request.json(); } catch { throw Object.assign(new Error("انتخاب بازیکن معتبر نیست."), { status: 400 }); }
      const targetUid = typeof input.targetUid === "string" ? input.targetUid : "";
      if (!alive.includes(uid)) throw Object.assign(new Error("بازیکن حذف‌شده امکان اقدام ندارد."), { status: 403 });
      if (!alive.includes(targetUid)) throw Object.assign(new Error("هدف انتخاب‌شده زنده یا معتبر نیست."), { status: 400 });
      if (targetUid === uid && phase === "voting") throw Object.assign(new Error("در رأی‌گیری نمی‌توانید به خودتان رأی دهید."), { status: 400 });
      let bucket, allowed = false;
      if (phase === "night") {
        const role = roles[uid];
        allowed = (role === "مافیا" && targetUid !== uid) || role === "پزشک" || role === "کارآگاه";
        bucket = "night_" + round;
      } else if (phase === "voting") {
        allowed = true;
        bucket = "vote_" + round;
      } else {
        throw Object.assign(new Error("در این مرحله امکان ثبت انتخاب وجود ندارد."), { status: 409 });
      }
      if (!allowed) throw Object.assign(new Error("نقش شما در این مرحله اجازه این اقدام را ندارد."), { status: 403 });
      const existing = gf.actions?.mapValue?.fields?.[bucket]?.mapValue?.fields || {};
      if (existing[uid]) throw Object.assign(new Error("انتخاب شما قبلاً ثبت شده است."), { status: 409 });
      const nextBucket = { ...existing, [uid]: { stringValue: targetUid } };
      const writes = [{
        update: { name: baseGame, fields: { actions: { mapValue: { fields: { [bucket]: { mapValue: { fields: nextBucket } } } } }, updatedAt: { timestampValue: now } } },
        updateMask: { fieldPaths: ["actions." + bucket, "updatedAt"] },
        currentDocument: { updateTime: gameDoc.updateTime }
      }];
      await commit(writes);
      return response({ success: true, submitted: true, phase, round }, 200, origin);
    }

    if (room.hostUid !== uid) throw Object.assign(new Error("فقط گرداننده اتاق می‌تواند مرحله را جلو ببرد."), { status: 403 });
    if (phase === "night") {
      const nightActions = gf.actions?.mapValue?.fields?.["night_" + round]?.mapValue?.fields || {};
      const required = alive.filter(player => ["مافیا", "پزشک", "کارآگاه"].includes(roles[player]));
      const missing = required.filter(player => !nightActions[player]);
      if (missing.length) throw Object.assign(new Error("هنوز همه نقش‌های ویژه انتخاب خود را ثبت نکرده‌اند."), { status: 409 });
      const mafiaTargets = alive.filter(player => roles[player] === "مافیا").map(player => nightActions[player]?.stringValue).filter(Boolean);
      const doctor = alive.find(player => roles[player] === "پزشک");
      const detective = alive.find(player => roles[player] === "کارآگاه");
      const protectedUid = doctor ? nightActions[doctor]?.stringValue : "";
      const counts = {};
      mafiaTargets.forEach(target => { counts[target] = (counts[target] || 0) + 1; });
      const attackTarget = Object.keys(counts).sort((a,b) => counts[b]-counts[a])[0] || "";
      const killed = attackTarget && attackTarget !== protectedUid ? attackTarget : "";
      const nextEliminated = killed ? [...eliminated, killed] : eliminated;
      const privateResults = { ...(gf.privateResults?.mapValue?.fields || {}) };
      if (detective && nightActions[detective]) {
        const inspected = nightActions[detective].stringValue;
        privateResults[detective] = { stringValue: roles[inspected] === "مافیا" ? "مافیا" : "شهروند" };
      }
      const updates = {
        phase: { stringValue: "day" },
        phaseDeadline: { timestampValue: new Date(Date.now() + 180000).toISOString() },
        eliminated: { arrayValue: { values: nextEliminated.map(value => ({ stringValue: value })) } },
        privateResults: { mapValue: { fields: privateResults } },
        lastNightResult: { stringValue: killed ? "یک بازیکن در شب حذف شد." : "در شب کسی حذف نشد." },
        updatedAt: { timestampValue: now }
      };
      const mafiaAlive = alive.filter(player => roles[player] === "مافیا").length - (killed && roles[killed] === "مافیا" ? 1 : 0);
      const townAlive = alive.length - (killed ? 1 : 0) - mafiaAlive;
      if (mafiaAlive === 0 || mafiaAlive >= townAlive) updates.status = { stringValue: "finished" };
      await commit([{ update: { name: baseGame, fields: updates },
        updateMask: { fieldPaths: Object.keys(updates) }, currentDocument: { updateTime: gameDoc.updateTime } }]);
      return response({ success: true, phase: mafiaAlive === 0 || mafiaAlive >= townAlive ? "finished" : "day",
        eliminated: nextEliminated, lastNightResult: updates.lastNightResult.stringValue }, 200, origin);
    }
    if (phase === "day") {
      await commit([{ update: { name: baseGame, fields: { phase: { stringValue: "voting" }, phaseDeadline: { timestampValue: new Date(Date.now() + 60000).toISOString() }, updatedAt: { timestampValue: now } } },
        updateMask: { fieldPaths: ["phase", "updatedAt"] }, currentDocument: { updateTime: gameDoc.updateTime } }]);
      return response({ success: true, phase: "voting" }, 200, origin);
    }
    if (phase === "voting") {
      const votes = gf.actions?.mapValue?.fields?.["vote_" + round]?.mapValue?.fields || {};
      const missing = alive.filter(player => !votes[player]);
      if (missing.length) throw Object.assign(new Error("برای پایان رأی‌گیری باید همه بازیکنان زنده رأی بدهند."), { status: 409 });
      const tally = {};
      Object.values(votes).forEach(value => { const target = value.stringValue; tally[target] = (tally[target] || 0) + 1; });
      const ranked = Object.entries(tally).sort((a,b) => b[1]-a[1]);
      const eliminatedByVote = ranked.length && (!ranked[1] || ranked[0][1] > ranked[1][1]) ? ranked[0][0] : "";
      const nextEliminated = eliminatedByVote ? [...eliminated, eliminatedByVote] : eliminated;
      const nextAlive = room.players.filter(player => !nextEliminated.includes(player));
      const mafiaAlive = nextAlive.filter(player => roles[player] === "مافیا").length;
      const townAlive = nextAlive.length - mafiaAlive;
      const finished = mafiaAlive === 0 || mafiaAlive >= townAlive;
      const updates = {
        phase: { stringValue: finished ? "finished" : "night" },
        phaseDeadline: { timestampValue: finished ? now : new Date(Date.now() + 90000).toISOString() },
        round: { integerValue: String(round + 1) },
        eliminated: { arrayValue: { values: nextEliminated.map(value => ({ stringValue: value })) } },
        lastVoteResult: { stringValue: eliminatedByVote ? "یک بازیکن با رأی‌گیری حذف شد." : "رأی‌گیری مساوی شد و کسی حذف نشد." },
        updatedAt: { timestampValue: now }
      };
      if (finished) updates.status = { stringValue: "finished" };
      await commit([{ update: { name: baseGame, fields: updates },
        updateMask: { fieldPaths: Object.keys(updates) }, currentDocument: { updateTime: gameDoc.updateTime } }]);
      return response({ success: true, phase: updates.phase.stringValue, round: round + 1,
        eliminated: nextEliminated, lastVoteResult: updates.lastVoteResult.stringValue }, 200, origin);
    }
    throw Object.assign(new Error("مرحله بازی قابل انتقال نیست."), { status: 409 });
  }

  if (pathParts.length === 2 && method === "POST") {
    const roomId = pathParts[1].toUpperCase();
    if (!/^[A-Z0-9]{6,16}$/.test(roomId)) throw Object.assign(new Error("شناسه اتاق معتبر نیست."), { status: 400 });
    const action = url.searchParams.get("action");
    const doc = await adminFirestoreGet(accessToken, "gameRooms/" + roomId);
    if (!doc) throw Object.assign(new Error("اتاق پیدا نشد یا بسته شده است."), { status: 404 });
    const room = roomJson(doc);
    if (room.status !== "waiting") throw Object.assign(new Error("این اتاق دیگر فعال نیست."), { status: 409 });

    if (action === "start") {
      if (room.hostUid !== uid) throw Object.assign(new Error("فقط سازنده اتاق می‌تواند بازی را شروع کند."), { status: 403 });
      if (room.players.length < 4) throw Object.assign(new Error("برای شروع بازی حداقل ۴ بازیکن لازم است."), { status: 409 });
      const gameAlreadyExists = await adminFirestoreGet(accessToken, "gameSessions/" + roomId);
      if (gameAlreadyExists) throw Object.assign(new Error("برای این اتاق قبلاً بازی شروع شده است."), { status: 409 });

      const shuffled = [...room.players];
      for (let i = shuffled.length - 1; i > 0; i--) {
        const j = crypto.getRandomValues(new Uint32Array(1))[0] % (i + 1);
        [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
      }
      const mafiaCount = Math.max(1, Math.floor(shuffled.length / 3));
      const roleAssignments = {};
      shuffled.forEach((playerUid, index) => {
        let role = "شهروند";
        if (index < mafiaCount) role = "مافیا";
        else if (index === mafiaCount && shuffled.length >= 6) role = "کارآگاه";
        else if (index === mafiaCount + 1 && shuffled.length >= 7) role = "پزشک";
        roleAssignments[playerUid] = { stringValue: role };
      });

      const now = new Date().toISOString();
      const gameFields = {
        roomId: { stringValue: roomId },
        hostUid: { stringValue: room.hostUid },
        playerUids: { arrayValue: { values: room.players.map(value => ({ stringValue: value })) } },
        roleAssignments: { mapValue: { fields: roleAssignments } },
        status: { stringValue: "active" },
        phase: { stringValue: "night" },
        phaseDeadline: { timestampValue: new Date(Date.now() + 90000).toISOString() },
        round: { integerValue: "1" },
        createdAt: { timestampValue: now },
        updatedAt: { timestampValue: now }
      };
      const write = await fetch(base + ":commit", {
        method: "POST", headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
        body: JSON.stringify({ writes: [
          {
            update: { name: base + "/gameRooms/" + roomId, fields: {
              status: { stringValue: "active" }, gameStartedAt: { timestampValue: now }, updatedAt: { timestampValue: now }
            } },
            updateMask: { fieldPaths: ["status", "gameStartedAt", "updatedAt"] },
            currentDocument: { updateTime: doc.updateTime }
          },
          {
            update: { name: base + "/gameSessions/" + roomId, fields: gameFields },
            currentDocument: { exists: false }
          }
        ] })
      });
      const result = await write.json();
      if (!write.ok) throw Object.assign(new Error(result.error?.message || "شروع بازی انجام نشد؛ دوباره تلاش کنید."), { status: 409 });
      const ownRole = roleAssignments[uid]?.stringValue || "";
      return response({ success: true, roomId, status: "active", phase: "night", round: 1, ownRole, playerCount: room.players.length }, 200, origin);
    }

    if (action === "join") {
      if (!controls.allowRoomJoining) throw Object.assign(new Error("ورود به اتاق‌ها توسط مدیر غیرفعال شده است."), { status: 403 });
      if (room.players.includes(uid)) return response({ success: true, room }, 200, origin);
      if (room.players.length >= room.capacity) throw Object.assign(new Error("ظرفیت اتاق تکمیل است."), { status: 409 });
      const players = [...room.players, uid];
      const now = new Date().toISOString();
      const write = await fetch(base + ":commit", {
        method: "POST", headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
        body: JSON.stringify({ writes: [{
          update: { name: base + "/gameRooms/" + roomId, fields: {
            players: { arrayValue: { values: players.map(value => ({ stringValue: value })) } },
            playerCount: { integerValue: String(players.length) }, updatedAt: { timestampValue: now }
          } },
          updateMask: { fieldPaths: ["players", "playerCount", "updatedAt"] },
          currentDocument: { updateTime: doc.updateTime }
        }] })
      });
      const result = await write.json();
      if (!write.ok) throw Object.assign(new Error(result.error?.message || "ورود به اتاق انجام نشد؛ دوباره تلاش کنید."), { status: 409 });
      return response({ success: true, room: { ...room, players, playerCount: players.length } }, 200, origin);
    }

    if (action === "leave") {
      if (!room.players.includes(uid)) return response({ success: true }, 200, origin);
      const isHost = room.hostUid === uid;
      const players = room.players.filter(value => value !== uid);
      const now = new Date().toISOString();
      const fields = isHost ? { status: { stringValue: "closed" }, players: { arrayValue: { values: [] } }, playerCount: { integerValue: "0" }, updatedAt: { timestampValue: now } } : {
        players: { arrayValue: { values: players.map(value => ({ stringValue: value })) } },
        playerCount: { integerValue: String(players.length) }, updatedAt: { timestampValue: now }
      };
      const fieldPaths = isHost ? ["status", "players", "playerCount", "updatedAt"] : ["players", "playerCount", "updatedAt"];
      const write = await fetch(base + ":commit", {
        method: "POST", headers: { authorization: "Bearer " + accessToken, "content-type": "application/json" },
        body: JSON.stringify({ writes: [{
          update: { name: base + "/gameRooms/" + roomId, fields },
          updateMask: { fieldPaths }, currentDocument: { updateTime: doc.updateTime }
        }] })
      });
      const result = await write.json();
      if (!write.ok) throw Object.assign(new Error(result.error?.message || "خروج از اتاق ناموفق بود؛ دوباره تلاش کنید."), { status: 409 });
      return response({ success: true, closed: isHost }, 200, origin);
    }
    throw Object.assign(new Error("عملیات اتاق معتبر نیست."), { status: 400 });
  }
  throw Object.assign(new Error("مسیر اتاق پیدا نشد."), { status: 404 });
}



async function adminAuthenticatedUid(request, env) {
 const h=request.headers.get("Authorization")||"", token=h.startsWith("Bearer ")?h.slice(7):"";
 if(!token) throw Object.assign(new Error("ورود مدیر لازم است."),{status:401});
 const r=await fetch("https://identitytoolkit.googleapis.com/v1/accounts:lookup?key="+firebaseApiKey(env),{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({idToken:token})});
 const d=await r.json().catch(()=>({}));
 if(!r.ok) {
  const code=d.error?.message||"UNKNOWN_AUTH_ERROR";
  console.error("Firebase admin token verification failed", JSON.stringify({httpStatus:r.status,firebaseError:code,projectId:FIREBASE_PROJECT_ID}));
  const message=code==="API_KEY_INVALID"||code==="API_KEY_SERVICE_BLOCKED"?"کلید Firebase برای اعتبارسنجی سمت سرور پذیرفته نشد ("+code+").":
   code==="INVALID_ID_TOKEN"||code==="TOKEN_EXPIRED"?"توکن ورود Firebase نامعتبر یا منقضی است ("+code+").":
   "اعتبارسنجی Firebase ناموفق بود ("+code+").";
  throw Object.assign(new Error(message),{status:401});
 }
 if(d.users?.[0]?.localId!==ADMIN_UID) throw Object.assign(new Error("دسترسی فقط برای مدیر اصلی مجاز است."),{status:403});
}
function adminField(v){
 if(!v)return null;
 if(v.stringValue!==undefined)return v.stringValue;
 if(v.integerValue!==undefined)return Number(v.integerValue);
 if(v.doubleValue!==undefined)return Number(v.doubleValue);
 if(v.booleanValue!==undefined)return v.booleanValue;
 if(v.timestampValue!==undefined)return v.timestampValue;
 if(v.arrayValue)return (v.arrayValue.values||[]).map(adminField);
 return null;
}
async function adminUsersApi(request,env,origin,url){
 await adminAuthenticatedUid(request, env);
 const token=await googleAccessToken(env);
 const base="https://firestore.googleapis.com/v1/projects/"+FIREBASE_PROJECT_ID+"/databases/(default)/documents";
 const parts=url.pathname.split("/").filter(Boolean);
 const coinMatch=parts.length===4&&parts[0]==="admin"&&parts[1]==="users"&&parts[3]==="coins"?[null,parts[2]]:null;
 if(coinMatch){
  if(request.method!=="POST")throw Object.assign(new Error("روش درخواست پشتیبانی نمی‌شود."),{status:405});
  const uid=coinMatch[1];
  if(uid===ADMIN_UID)throw Object.assign(new Error("تغییر موجودی حساب مدیر مجاز نیست."),{status:400});
  let input;try{input=await request.json();}catch{throw Object.assign(new Error("درخواست نامعتبر است."),{status:400});}
  const delta=Number(input.delta),reason=typeof input.reason==="string"?input.reason.trim().slice(0,160):"";
  if(!Number.isSafeInteger(delta)||delta===0||Math.abs(delta)>100000||!reason)throw Object.assign(new Error("مقدار سکه باید عدد صحیح بین ۱ تا ۱۰۰٬۰۰۰ و دلیل تغییر الزامی باشد."),{status:400});
  const user=await adminFirestoreGet(token,"users/"+uid);
  if(!user)throw Object.assign(new Error("کاربر پیدا نشد."),{status:404});
  const current=Number(user.fields?.coins?.integerValue||0),next=current+delta;
  if(next<0)throw Object.assign(new Error("موجودی کاربر نمی‌تواند منفی شود."),{status:409});
  const auditId=crypto.randomUUID().replace(/-/g,"");
  const now=new Date().toISOString();
  const write=await fetch(base+":commit",{method:"POST",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({writes:[
   {update:{name:base+"/users/"+uid,fields:{coins:{integerValue:String(next)}}},updateMask:{fieldPaths:["coins"]},currentDocument:{updateTime:user.updateTime}},
   {update:{name:base+"/adminAudit/"+auditId,fields:{action:{stringValue:"coin_adjustment"},targetUid:{stringValue:uid},delta:{integerValue:String(delta)},balanceBefore:{integerValue:String(current)},balanceAfter:{integerValue:String(next)},reason:{stringValue:reason},adminUid:{stringValue:ADMIN_UID},createdAt:{timestampValue:now}}},currentDocument:{exists:false}}
  ]})});
  const result=await write.json();
  if(!write.ok)throw Object.assign(new Error(result.error?.message||"ثبت تغییر سکه ناموفق بود؛ دوباره فهرست را تازه کنید."),{status:write.status===409?409:500});
  return response({success:true,uid,coins:next,delta},200,origin);
 }
 if(request.method!=="GET")throw Object.assign(new Error("روش درخواست پشتیبانی نمی‌شود."),{status:405});
 let nextPageToken="",documents=[],pageCount=0;
 do{
  const endpoint=base+"/users?pageSize=100"+(nextPageToken?"&pageToken="+encodeURIComponent(nextPageToken):"");
  const r=await fetch(endpoint,{headers:{authorization:"Bearer "+token}});
  const d=await r.json();
  if(!r.ok)throw new Error(d.error?.message||"دریافت کاربران ناموفق بود.");
  documents.push(...(d.documents||[]));
  nextPageToken=d.nextPageToken||"";
  pageCount++;
 }while(nextPageToken&&pageCount<100);
 const users=documents.map(doc=>{
  const uid=doc.name.split("/").pop();
  const f=Object.fromEntries(Object.entries(doc.fields||{}).map(([k,v])=>[k,adminField(v)]));
  return {uid,username:f.username||("mafia_"+uid.toLowerCase()),firstName:f.firstName||"",lastName:f.lastName||"",nickname:f.nickname||"",phone:f.phone||"",coins:Number(f.coins||0),inviteCode:f.inviteCode||""};
 });
 const q=(url.searchParams.get("q")||"").trim().toLowerCase();
 const filtered=q?users.filter(u=>[u.uid,u.username,u.firstName,u.lastName,u.nickname,u.phone,u.inviteCode].some(v=>String(v).toLowerCase().includes(q))):users;
 return response({users:filtered,total:users.length,filtered:filtered.length,hasMore:!!nextPageToken},200,origin);
}


async function publicGalleryApi(request, env, origin) {
 if (request.method !== "GET") throw Object.assign(new Error("روش درخواست پشتیبانی نمی‌شود."), { status: 405 });
 const currentUid = await verifiedUid(request, env);
 const token = await googleAccessToken(env);
 const base = "https://firestore.googleapis.com/v1/projects/" + FIREBASE_PROJECT_ID + "/databases/(default)/documents";
 const r = await fetch(base + "/publicGallery?pageSize=1000", { headers: { authorization: "Bearer " + token } });
 const d = await r.json();
 if (!r.ok) throw Object.assign(new Error(d.error?.message || "دریافت گالری ناموفق بود."), { status: 500 });
 const photos = (d.documents || []).map(doc => {
  const f = doc.fields || {};
  return { id: f.photoId?.stringValue || doc.name.split("/").pop(), uid: f.uid?.stringValue || "", url: f.url?.stringValue || "" };
 }).filter(p => p.uid && p.url);
 const owners = [...new Set(photos.map(p => p.uid).filter(uid => uid !== currentUid))];
 const privacy = await Promise.all(owners.map(async uid => {
  try {
   const settings = await adminFirestoreGet(token, "userSettings/" + uid);
   return [uid, settings?.fields?.galleryPublic?.booleanValue !== false];
  } catch { return [uid, false]; }
 }));
 const visibility = new Map(privacy);
 return response({ photos: photos.filter(p => p.uid === currentUid || visibility.get(p.uid) !== false) }, 200, origin);
}

async function verifiedUid(request, env) {
  const h=request.headers.get("Authorization")||"", token=h.startsWith("Bearer ")?h.slice(7):"";
  if(!token) throw Object.assign(new Error("ورود کاربر لازم است."),{status:401});
  const r=await fetch("https://identitytoolkit.googleapis.com/v1/accounts:lookup?key="+firebaseApiKey(env),{method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify({idToken:token})});
  if(!r.ok) throw Object.assign(new Error("نشست کاربر معتبر نیست؛ دوباره وارد شوید."),{status:401});
  const d=await r.json(),uid=d.users?.[0]?.localId;
  if(!uid) throw Object.assign(new Error("حساب کاربری پیدا نشد."),{status:401});
  return uid;
}
function storeProductJson(doc){
 const f=doc.fields||{};
 return {id:doc.name.split("/").pop(),name:f.name?.stringValue||"",description:f.description?.stringValue||"",
  category:f.category?.stringValue||"other",icon:f.icon?.stringValue||"🎁",
  priceCoins:Number(f.priceCoins?.integerValue||0),active:f.active?.booleanValue??true,
  imageUrl:f.imageUrl?.stringValue||""};
}
function storeProductFields(input){
 const name=typeof input.name==="string"?input.name.trim().slice(0,60):"";
 const description=typeof input.description==="string"?input.description.trim().slice(0,240):"";
 const category=["avatar","frame","sticker","vip","other"].includes(input.category)?input.category:"other";
 const icon=typeof input.icon==="string"?input.icon.trim().slice(0,8):"🎁";
 const priceCoins=Number(input.priceCoins);
 const active=input.active!==false;
 const imageUrl=typeof input.imageUrl==="string"?input.imageUrl.trim().slice(0,500):"";
 if(!name||!Number.isSafeInteger(priceCoins)||priceCoins<1||priceCoins>10000000)throw Object.assign(new Error("نام محصول و قیمت معتبر (۱ تا ۱۰٬۰۰۰٬۰۰۰ سکه) الزامی است."),{status:400});
 if(imageUrl&&!/^https:\/\/.+/i.test(imageUrl))throw Object.assign(new Error("آدرس تصویر باید با https شروع شود."),{status:400});
 return {name:{stringValue:name},description:{stringValue:description},category:{stringValue:category},icon:{stringValue:icon||"🎁"},
  priceCoins:{integerValue:String(priceCoins)},active:{booleanValue:active},imageUrl:{stringValue:imageUrl}};
}
async function storeApi(request,env,origin,url){
 const uid=await verifiedUid(request,env),token=await googleAccessToken(env);
 const base="https://firestore.googleapis.com/v1/projects/"+FIREBASE_PROJECT_ID+"/databases/(default)/documents";
 if(url.pathname==="/store/balance"&&request.method==="GET"){
   let user=await adminFirestoreGet(token,"users/"+uid);
   if(!user){
    const created=await fetch(base+"/users?documentId="+encodeURIComponent(uid),{
     method:"POST",headers:{authorization:"Bearer "+token,"content-type":"application/json"},
     body:JSON.stringify({fields:{coins:{integerValue:"0"}}})
    });
    const createdJson=await created.json();
    if(!created.ok)throw Object.assign(new Error(createdJson.error?.message||"ساخت کیف پول کاربر ناموفق بود."),{status:created.status});
    user=createdJson;
   }
   return response({success:true,coins:Number(user.fields?.coins?.integerValue||0)},200,origin);
  }
  if(url.pathname==="/store/catalog"&&request.method==="GET"){
  const [r,user]=await Promise.all([
   fetch(base+"/storeProducts?pageSize=100",{headers:{authorization:"Bearer "+token}}),
   adminFirestoreGet(token,"users/"+uid)
  ]);
  const d=await r.json();if(!r.ok)throw new Error(d.error?.message||"دریافت فروشگاه ناموفق بود.");
  const products=(d.documents||[]).map(storeProductJson).filter(p=>p.active).sort((a,b)=>a.priceCoins-b.priceCoins);
  const ownedProductIds=(user?.fields?.ownedProductIds?.arrayValue?.values||[]).map(v=>v.stringValue||"");
  return response({success:true,products,ownedProductIds},200,origin);
 }
 if(url.pathname.startsWith("/store/purchase/")&&request.method==="POST"){
  const id=url.pathname.split("/").pop();
  if(!/^[A-Za-z0-9_-]{1,80}$/.test(id))throw Object.assign(new Error("شناسه محصول معتبر نیست."),{status:400});
  const [product,user]=await Promise.all([adminFirestoreGet(token,"storeProducts/"+id),adminFirestoreGet(token,"users/"+uid)]);
  if(!product||product.fields?.active?.booleanValue!==true)throw Object.assign(new Error("این محصول دیگر در دسترس نیست."),{status:404});
  if(!user)throw Object.assign(new Error("پروفایل کاربر پیدا نشد."),{status:404});
  const p=storeProductJson(product),balance=Number(user.fields?.coins?.integerValue||0);
  const ownedProductIds=(user.fields?.ownedProductIds?.arrayValue?.values||[]).map(v=>v.stringValue||"");
  if(ownedProductIds.includes(id))throw Object.assign(new Error("این محصول را قبلاً خریده‌اید."),{status:409});
  if(!Number.isSafeInteger(p.priceCoins)||p.priceCoins<1)throw Object.assign(new Error("قیمت محصول معتبر نیست."),{status:409});
  if(balance<p.priceCoins)throw Object.assign(new Error("موجودی سکه شما برای خرید این محصول کافی نیست."),{status:409});
  const next=balance-p.priceCoins,purchaseId=crypto.randomUUID().replace(/-/g,""),now=new Date().toISOString();
  const nextOwned=[...ownedProductIds,id];
  const commit=await fetch(base+":commit",{method:"POST",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({writes:[
   {update:{name:base+"/users/"+uid,fields:{
    coins:{integerValue:String(next)},
    ownedProductIds:{arrayValue:{values:nextOwned.map(value=>({stringValue:value}))}}
   }},updateMask:{fieldPaths:["coins","ownedProductIds"]},currentDocument:{updateTime:user.updateTime}},
   {update:{name:base+"/storePurchases/"+purchaseId,fields:{purchaseId:{stringValue:purchaseId},uid:{stringValue:uid},productId:{stringValue:id},productName:{stringValue:p.name},priceCoins:{integerValue:String(p.priceCoins)},createdAt:{timestampValue:now},status:{stringValue:"completed"}}},currentDocument:{exists:false}}
  ]})});
  const result=await commit.json();
  if(!commit.ok)throw Object.assign(new Error(result.error?.message||"خرید ثبت نشد؛ موجودی را تازه کنید و دوباره تلاش کنید."),{status:commit.status===409?409:500});
  return response({success:true,purchaseId,coins:next,product:p},200,origin);
 }
 if(url.pathname==="/store/my-purchases"&&request.method==="GET"){
  const r=await fetch(base+"/storePurchases?pageSize=100",{headers:{authorization:"Bearer "+token}});
  const d=await r.json();if(!r.ok)throw new Error(d.error?.message||"دریافت سوابق خرید ناموفق بود.");
  const purchases=(d.documents||[]).map(doc=>{const f=doc.fields||{};return {id:doc.name.split("/").pop(),uid:f.uid?.stringValue||"",productName:f.productName?.stringValue||"",priceCoins:Number(f.priceCoins?.integerValue||0),createdAt:f.createdAt?.timestampValue||"",status:f.status?.stringValue||""};}).filter(p=>p.uid===uid).sort((a,b)=>b.createdAt.localeCompare(a.createdAt));
  return response({success:true,purchases},200,origin);
 }
 throw Object.assign(new Error("مسیر فروشگاه پیدا نشد."),{status:404});
}
async function adminStoreApi(request,env,origin,url){
 await adminAuthenticatedUid(request, env);
 const token=await googleAccessToken(env),base="https://firestore.googleapis.com/v1/projects/"+FIREBASE_PROJECT_ID+"/databases/(default)/documents";
 const parts=url.pathname.split("/").filter(Boolean);
 if(parts.length===3&&parts[2]==="products"&&request.method==="GET"){
  const r=await fetch(base+"/storeProducts?pageSize=100",{headers:{authorization:"Bearer "+token}});
  const d=await r.json();if(!r.ok)throw new Error(d.error?.message||"دریافت محصولات ناموفق بود.");
  return response({products:(d.documents||[]).map(storeProductJson)},200,origin);
 }
 if(parts.length===3&&parts[2]==="products"&&request.method==="POST"){
  const input=await request.json(),fields=storeProductFields(input),id=crypto.randomUUID().replace(/-/g,"").slice(0,20);
  fields.createdAt={timestampValue:new Date().toISOString()};
  const r=await fetch(base+"/storeProducts?documentId="+id,{method:"POST",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({fields})});
  const d=await r.json();if(!r.ok)throw Object.assign(new Error(d.error?.message||"ساخت محصول ناموفق بود."),{status:400});
  return response({success:true,product:storeProductJson(d)},201,origin);
 }
 if(parts.length===4&&parts[2]==="products"&&["PATCH","DELETE"].includes(request.method)){
  const id=parts[3];if(!/^[A-Za-z0-9_-]{1,80}$/.test(id))throw Object.assign(new Error("شناسه محصول معتبر نیست."),{status:400});
  const current=await adminFirestoreGet(token,"storeProducts/"+id);if(!current)throw Object.assign(new Error("محصول پیدا نشد."),{status:404});
  const fields=request.method==="DELETE"?{active:{booleanValue:false}}:storeProductFields(await request.json());
  const fieldPaths=Object.keys(fields);
  const r=await fetch(base+"/storeProducts/"+id+"?"+fieldPaths.map(k=>"updateMask.fieldPaths="+encodeURIComponent(k)).join("&"),{method:"PATCH",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({fields})});
  const d=await r.json();if(!r.ok)throw Object.assign(new Error(d.error?.message||"ذخیره محصول ناموفق بود."),{status:400});
  return response({success:true,product:storeProductJson(d)},200,origin);
 }
 if(parts.length===3&&parts[2]==="purchases"&&request.method==="GET"){
  const r=await fetch(base+"/storePurchases?pageSize=100",{headers:{authorization:"Bearer "+token}});
  const d=await r.json();if(!r.ok)throw new Error(d.error?.message||"دریافت خریدها ناموفق بود.");
  const purchases=(d.documents||[]).map(doc=>{const f=doc.fields||{};return {id:doc.name.split("/").pop(),uid:f.uid?.stringValue||"",productName:f.productName?.stringValue||"",priceCoins:Number(f.priceCoins?.integerValue||0),createdAt:f.createdAt?.timestampValue||"",status:f.status?.stringValue||""};}).sort((a,b)=>b.createdAt.localeCompare(a.createdAt));
  return response({purchases},200,origin);
 }
 throw Object.assign(new Error("مسیر مدیریت فروشگاه پیدا نشد."),{status:404});
}

async function adminCoinTransactionsApi(request, env, origin) {
 await adminAuthenticatedUid(request, env);
 if (request.method !== "GET") throw Object.assign(new Error("روش درخواست پشتیبانی نمی‌شود."), { status: 405 });
 const token = await googleAccessToken(env);
 const base = "https://firestore.googleapis.com/v1/projects/" + FIREBASE_PROJECT_ID + "/databases/(default)/documents";
 async function list(name) {
  const r = await fetch(base + "/" + name + "?pageSize=1000", { headers: { authorization: "Bearer " + token } });
  const d = await r.json();
  if (!r.ok) throw new Error(d.error?.message || "دریافت سوابق سکه ناموفق بود.");
  return d.documents || [];
 }
 const [audits, purchases, claims] = await Promise.all([
  list("adminAudit"), list("storePurchases"), list("referralClaims")
 ]);
 const transactions = [];
 for (const doc of audits) {
  const f = doc.fields || {};
  if (f.action?.stringValue !== "coin_adjustment") continue;
  transactions.push({
   id: doc.name.split("/").pop(), type: "adjustment", uid: f.targetUid?.stringValue || "",
   delta: Number(f.delta?.integerValue || 0), reason: f.reason?.stringValue || "تغییر توسط مدیر",
   createdAt: f.createdAt?.timestampValue || ""
  });
 }
 for (const doc of purchases) {
  const f = doc.fields || {};
  transactions.push({
   id: doc.name.split("/").pop(), type: "purchase", uid: f.uid?.stringValue || "",
   delta: -Number(f.priceCoins?.integerValue || 0), reason: "خرید: " + (f.productName?.stringValue || "محصول فروشگاه"),
   createdAt: f.createdAt?.timestampValue || ""
  });
 }
 for (const doc of claims) {
  const f = doc.fields || {}, newReward = Number(f.newUserRewardCoins?.integerValue || f.rewardCoins?.integerValue || 0), inviterReward = Number(f.inviterRewardCoins?.integerValue || f.rewardCoins?.integerValue || 0);
  const createdAt = f.createdAt?.timestampValue || "", claimId = doc.name.split("/").pop();
  const newUid = f.newUserUid?.stringValue || "", inviterUid = f.inviterUid?.stringValue || "";
  if (newUid) transactions.push({ id: claimId + "-new", type: "referral", uid: newUid, delta: newReward, reason: "پاداش دعوت (دعوت‌شونده)", createdAt });
  if (inviterUid) transactions.push({ id: claimId + "-inviter", type: "referral", uid: inviterUid, delta: inviterReward, reason: "پاداش دعوت (معرف)", createdAt });
 }
 transactions.sort((x, y) => y.createdAt.localeCompare(x.createdAt));
 return response({ transactions: transactions.slice(0, 500), total: transactions.length }, 200, origin);
}


async function listAdminCollection(token, name, limit=500) {
 const base="https://firestore.googleapis.com/v1/projects/"+FIREBASE_PROJECT_ID+"/databases/(default)/documents";
 const r=await fetch(base+"/"+name+"?pageSize="+limit,{headers:{authorization:"Bearer "+token}});
 const d=await r.json(); if(!r.ok)throw new Error(d.error?.message||"دریافت اطلاعات ناموفق بود.");
 return d.documents||[];
}
function reportJson(doc){
 const f=doc.fields||{};
 return {id:doc.name.split("/").pop(),reporterUid:f.reporterUid?.stringValue||"",targetUid:f.targetUid?.stringValue||"",
 category:f.category?.stringValue||"other",details:f.details?.stringValue||"",context:f.context?.stringValue||"",
 status:f.status?.stringValue||"new",adminNote:f.adminNote?.stringValue||"",createdAt:f.createdAt?.timestampValue||""};
}
function announcementJson(doc){
 const f=doc.fields||{};
 return {id:doc.name.split("/").pop(),title:f.title?.stringValue||"",message:f.message?.stringValue||"",
 type:f.type?.stringValue||"info",active:f.active?.booleanValue??true,createdAt:f.createdAt?.timestampValue||""};
}
async function reportsAnnouncementsApi(request,env,origin,url){
 const base="https://firestore.googleapis.com/v1/projects/"+FIREBASE_PROJECT_ID+"/databases/(default)/documents";
 const path=url.pathname;
 if(path==="/reports"&&request.method==="POST"){
  const uid=await verifiedUid(request,env); let input;
  try{input=await request.json();}catch{throw Object.assign(new Error("اطلاعات گزارش نامعتبر است."),{status:400});}
  const targetUid=typeof input.targetUid==="string"?input.targetUid.trim().slice(0,128):"";
  const category=["cheating","abuse","harassment","privacy","other"].includes(input.category)?input.category:"other";
  const details=typeof input.details==="string"?input.details.trim().slice(0,1000):"";
  const context=typeof input.context==="string"?input.context.trim().slice(0,300):"";
  if(!details||details.length<8)throw Object.assign(new Error("شرح تخلف باید حداقل ۸ نویسه باشد."),{status:400});
  if(targetUid===uid)throw Object.assign(new Error("گزارش‌کردن حساب خودتان مجاز نیست."),{status:400});
  const id=crypto.randomUUID().replace(/-/g,""),now=new Date().toISOString();
  const fields={reporterUid:{stringValue:uid},targetUid:{stringValue:targetUid},category:{stringValue:category},details:{stringValue:details},context:{stringValue:context},status:{stringValue:"new"},createdAt:{timestampValue:now}};
  const r=await fetch(base+"/reports?documentId="+id,{method:"POST",headers:{authorization:"Bearer "+await googleAccessToken(env),"content-type":"application/json"},body:JSON.stringify({fields})});
  const d=await r.json();if(!r.ok)throw Object.assign(new Error(d.error?.message||"ثبت گزارش ناموفق بود."),{status:500});
  return response({success:true,id},201,origin);
 }
 if(path==="/announcements"&&request.method==="GET"){
  const token=await googleAccessToken(env),docs=await listAdminCollection(token,"announcements",200);
  const items=docs.map(announcementJson).filter(a=>a.active).sort((a,b)=>b.createdAt.localeCompare(a.createdAt));
  return response({announcements:items},200,origin);
 }
 if(path.startsWith("/admin/")){
  await adminAuthenticatedUid(request,env);
  const token=await googleAccessToken(env);
  if(path==="/admin/reports"&&request.method==="GET"){
   const reports=(await listAdminCollection(token,"reports",1000)).map(reportJson).sort((a,b)=>b.createdAt.localeCompare(a.createdAt));
   return response({reports},200,origin);
  }
  const reportMatch=path.match(/^\/admin\/reports\/([A-Za-z0-9_-]+)$/);
  if(reportMatch&&request.method==="PATCH"){
   const id=reportMatch[1];let input;try{input=await request.json();}catch{throw Object.assign(new Error("درخواست نامعتبر است."),{status:400});}
   const status=["new","reviewing","resolved","rejected"].includes(input.status)?input.status:"reviewing";
   const adminNote=typeof input.adminNote==="string"?input.adminNote.trim().slice(0,500):"";
   const fields={status:{stringValue:status},adminNote:{stringValue:adminNote},reviewedAt:{timestampValue:new Date().toISOString()}};
   const r=await fetch(base+"/reports/"+id+"?"+Object.keys(fields).map(k=>"updateMask.fieldPaths="+k).join("&"),{method:"PATCH",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({fields})});
   const d=await r.json();if(!r.ok)throw Object.assign(new Error(d.error?.message||"ثبت نتیجه رسیدگی ناموفق بود."),{status:400});
   return response({success:true,report:reportJson(d)},200,origin);
  }
  if(path==="/admin/announcements"&&request.method==="GET"){
   const announcements=(await listAdminCollection(token,"announcements",500)).map(announcementJson).sort((a,b)=>b.createdAt.localeCompare(a.createdAt));
   return response({announcements},200,origin);
  }
  if(path==="/admin/announcements"&&request.method==="POST"){
   let input;try{input=await request.json();}catch{throw Object.assign(new Error("اطلاعات اطلاعیه نامعتبر است."),{status:400});}
   const title=typeof input.title==="string"?input.title.trim().slice(0,100):"",message=typeof input.message==="string"?input.message.trim().slice(0,1500):"";
   const type=["info","warning","event"].includes(input.type)?input.type:"info";
   if(!title||!message)throw Object.assign(new Error("عنوان و متن اطلاعیه الزامی است."),{status:400});
   const id=crypto.randomUUID().replace(/-/g,""),fields={title:{stringValue:title},message:{stringValue:message},type:{stringValue:type},active:{booleanValue:input.active!==false},createdAt:{timestampValue:new Date().toISOString()}};
   const r=await fetch(base+"/announcements?documentId="+id,{method:"POST",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({fields})});
   const d=await r.json();if(!r.ok)throw Object.assign(new Error(d.error?.message||"انتشار اطلاعیه ناموفق بود."),{status:400});
   return response({success:true,announcement:announcementJson(d)},201,origin);
  }
  const annMatch=path.match(/^\/admin\/announcements\/([A-Za-z0-9_-]+)$/);
  if(annMatch&&["PATCH","DELETE"].includes(request.method)){
   const id=annMatch[1];let fields;
   if(request.method==="DELETE")fields={active:{booleanValue:false}};
   else{let input;try{input=await request.json();}catch{throw Object.assign(new Error("اطلاعات نامعتبر است."),{status:400});}
    fields={active:{booleanValue:input.active!==false}};
   }
   const r=await fetch(base+"/announcements/"+id+"?"+Object.keys(fields).map(k=>"updateMask.fieldPaths="+k).join("&"),{method:"PATCH",headers:{authorization:"Bearer "+token,"content-type":"application/json"},body:JSON.stringify({fields})});
   const d=await r.json();if(!r.ok)throw Object.assign(new Error(d.error?.message||"تغییر وضعیت اطلاعیه ناموفق بود."),{status:400});
   return response({success:true,announcement:announcementJson(d)},200,origin);
  }
 }
 throw Object.assign(new Error("مسیر گزارش یا اطلاعیه پیدا نشد."),{status:404});
}

function response(body, status, origin) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "access-control-allow-origin": origin || ALLOWED_ORIGIN,
      "access-control-allow-methods": "GET, POST, PATCH, DELETE, OPTIONS",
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
          "access-control-allow-methods": "GET, POST, PATCH, DELETE, OPTIONS",
          "access-control-allow-headers": "Authorization, Content-Type",
          "access-control-max-age": "86400",
          "vary": "Origin"
        }
      });
    }

    const url = new URL(request.url);
    if (url.pathname === "/reports" || url.pathname === "/announcements" || url.pathname.startsWith("/admin/reports") || url.pathname.startsWith("/admin/announcements")) { try { return await reportsAnnouncementsApi(request, env, ALLOWED_ORIGIN, url); } catch (error) { return response({ error: error.message || "خطای گزارش‌ها و اطلاعیه‌ها." }, error.status || 500, ALLOWED_ORIGIN); } }
    if (url.pathname === "/admin/users" || url.pathname.startsWith("/admin/users/")) { try { return await adminUsersApi(request, env, ALLOWED_ORIGIN, url); } catch (error) { return response({ error: error.message || "خطای مدیریت کاربران." }, error.status || 500, ALLOWED_ORIGIN); } }
    if (url.pathname.startsWith("/admin/store/")) { try { return await adminStoreApi(request, env, ALLOWED_ORIGIN, url); } catch (error) { return response({ error: error.message || "خطای مدیریت فروشگاه." }, error.status || 500, ALLOWED_ORIGIN); } }
    if (url.pathname.startsWith("/store/")) { try { return await storeApi(request, env, ALLOWED_ORIGIN, url); } catch (error) { return response({ error: error.message || "خطای فروشگاه." }, error.status || 500, ALLOWED_ORIGIN); } }
    if (url.pathname === "/admin/coin-transactions") {
      try { return await adminCoinTransactionsApi(request, env, ALLOWED_ORIGIN); }
      catch (error) { return response({ error: error.message || "خطای سوابق سکه." }, error.status || 500, ALLOWED_ORIGIN); }
    }
    if (url.pathname === "/gallery/public") {
      try { return await publicGalleryApi(request, env, ALLOWED_ORIGIN); }
      catch (error) { return response({ error: error.message || "خطای گالری عمومی." }, error.status || 500, ALLOWED_ORIGIN); }
    }
    if (url.pathname === "/referral/redeem" && request.method === "POST") {
      try { return await redeemReferral(request, env, ALLOWED_ORIGIN); }
      catch (error) { return response({ error: error.message || "خطا در ثبت دعوت." }, 500, ALLOWED_ORIGIN); }
    }
    if ((url.pathname === "/rooms" || /^\/rooms\/[A-Za-z0-9]+$/.test(url.pathname)) && (request.method === "GET" || request.method === "POST")) {
      try { return await roomsApi(request, env, ALLOWED_ORIGIN, url); }
      catch (error) { return response({ error: error.message || "خطای سرویس اتاق‌ها." }, error.status || 500, ALLOWED_ORIGIN); }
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
        `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${firebaseApiKey(env)}`,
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
