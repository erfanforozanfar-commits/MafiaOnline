package com.example.mafiaonline

// Latest profile and navigation polish build

import android.os.Bundle
import androidx.compose.animation.core.animateFloat
import android.graphics.Color as AndroidColor
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.Image
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.draw.clip
import androidx.compose.ui.res.painterResource
import androidx.compose.foundation.clickable
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.graphics.SolidColor
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import androidx.compose.ui.layout.ContentScale
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

private val Background = Color(0xFF09070D)
private val SurfaceDark = Color(0xFF171021)
private val Purple = Color(0xFF843BE8)
private val Neon = Color(0xFFBD85FF)
private val Gold = Color(0xFFE7B85B)
private val White = Color(0xFFF1EAF8)

data class AppSettings(
    val appName: String = "Mafia Online",
    val primaryColor: String = "#843BE8",
    val announcement: String = "به دنیای مافیا خوش آمدی!",
    val showShop: Boolean = true,
    val showChat: Boolean = true,
    val bannerUrl: String = "",
    val navHomeLabel: String = "خانه", val navHomeIcon: String = "⌂",
    val navGameLabel: String = "بازی", val navGameIcon: String = "♟",
    val navChatLabel: String = "چت", val navChatIcon: String = "◉",
    val navShopLabel: String = "فروشگاه", val navShopIcon: String = "◇",
    val navOrder: String = "home,game,chat,shop",
    val appEnabled: Boolean = true,
    val maintenanceMessage: String = "برنامه موقتاً غیرفعال است. لطفاً بعداً دوباره تلاش کنید.",
    val roomsEnabled: Boolean = true,
    val allowRoomCreation: Boolean = true,
    val allowRoomJoining: Boolean = true
)

private fun readString(fields: JSONObject, key: String, fallback: String): String =
    fields.optJSONObject(key)?.optString("stringValue", fallback)?.takeIf { it.isNotBlank() } ?: fallback

private fun readBoolean(fields: JSONObject, key: String, fallback: Boolean): Boolean =
    fields.optJSONObject(key)?.optBoolean("booleanValue", fallback) ?: fallback

private fun fetchAppSettings(): AppSettings {
    val endpoint = "https://firestore.googleapis.com/v1/projects/mafia-online-2b4d6/databases/(default)/documents/publicSettings/app?key=AIzaSyDWG4MSoXBuyXLXA0nSA8jVjOEncdmkBJ0"
    val connection = (URL(endpoint).openConnection() as HttpURLConnection).apply {
        requestMethod = "GET"
        connectTimeout = 10000
        readTimeout = 10000
    }
    return try {
        val response = connection.inputStream.bufferedReader().use { it.readText() }
        val fields = JSONObject(response).optJSONObject("fields") ?: return AppSettings()
        AppSettings(
            appName = readString(fields, "appName", "Mafia Online"),
            primaryColor = readString(fields, "primaryColor", "#843BE8"),
            announcement = readString(fields, "announcement", "به دنیای مافیا خوش آمدی!"),
            showShop = readBoolean(fields, "showShop", true),
            showChat = readBoolean(fields, "showChat", true),
            bannerUrl = readString(fields, "bannerUrl", ""),
            navHomeLabel = readString(fields, "navHomeLabel", "خانه"),
            navHomeIcon = readString(fields, "navHomeIcon", "⌂"),
            navGameLabel = readString(fields, "navGameLabel", "بازی"),
            navGameIcon = readString(fields, "navGameIcon", "♟"),
            navChatLabel = readString(fields, "navChatLabel", "چت"),
            navChatIcon = readString(fields, "navChatIcon", "◉"),
            navShopLabel = readString(fields, "navShopLabel", "فروشگاه"),
            navShopIcon = readString(fields, "navShopIcon", "◇"),
            navOrder = readString(fields, "navOrder", "home,game,chat,shop"),
            appEnabled = readBoolean(fields, "appEnabled", true),
            maintenanceMessage = readString(fields, "maintenanceMessage", "برنامه موقتاً غیرفعال است. لطفاً بعداً دوباره تلاش کنید."),
            roomsEnabled = readBoolean(fields, "roomsEnabled", true),
            allowRoomCreation = readBoolean(fields, "allowRoomCreation", true),
            allowRoomJoining = readBoolean(fields, "allowRoomJoining", true)
        )
    } finally {
        connection.disconnect()
    }
}

private const val FIREBASE_API_KEY = "AIzaSyDWG4MSoXBuyXLXA0nSA8jVjOEncdmkBJ0"
private const val AUTH_PREFS = "mafia_auth"

data class LoginSession(val phone: String, val idToken: String, val refreshToken: String, val uid: String)

private fun normalizeIranPhone(raw: String): String? {
    var digits = raw.filter { it.isDigit() }
    if (digits.startsWith("0098")) digits = digits.drop(2)
    if (digits.startsWith("0")) digits = "98" + digits.drop(1)
    if (digits.startsWith("9") && digits.length == 10) digits = "98" + digits
    return digits.takeIf { it.matches(Regex("989\\d{9}")) }
}

private fun phoneLoginEmail(phone: String) = "$phone@phone.mafia-online.invalid"

private fun firebasePost(url: String, body: JSONObject): JSONObject {
    val connection = (URL(url).openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"
        connectTimeout = 15000
        readTimeout = 15000
        doOutput = true
        setRequestProperty("Content-Type", "application/json")
    }
    return try {
        connection.outputStream.bufferedWriter().use { it.write(body.toString()) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val response = stream.bufferedReader().use { it.readText() }
        val json = JSONObject(response)
        if (connection.responseCode !in 200..299) {
            val code = json.optJSONObject("error")?.optString("message", "خطای ورود") ?: "خطای ورود"
            throw IllegalStateException(
                when {
                    code.contains("EMAIL_EXISTS") -> "این شماره قبلاً ثبت‌نام شده است؛ وارد حساب شوید."
                    code.contains("INVALID_LOGIN_CREDENTIALS") || code.contains("EMAIL_NOT_FOUND") || code.contains("INVALID_PASSWORD") -> "شماره یا رمز عبور اشتباه است."
                    code.contains("WEAK_PASSWORD") -> "رمز عبور باید حداقل ۶ کاراکتر باشد."
                    code.contains("OPERATION_NOT_ALLOWED") -> "ورود با ایمیل و رمز عبور در Firebase فعال نشده است."
                    code.contains("TOO_MANY_ATTEMPTS") -> "تلاش‌های زیادی انجام شده؛ کمی بعد دوباره امتحان کنید."
                    else -> "خطای سرویس ورود: $code"
                }
            )
        }
        json
    } finally {
        connection.disconnect()
    }
}

private fun createOrLogin(phone: String, password: String, create: Boolean): LoginSession {
    val normalized = normalizeIranPhone(phone) ?: throw IllegalArgumentException("شماره موبایل ایران را به‌صورت 09xxxxxxxxx وارد کنید.")
    if (password.length < 6) throw IllegalArgumentException("رمز عبور باید حداقل ۶ کاراکتر باشد.")
    val action = if (create) "signUp" else "signInWithPassword"
    val body = JSONObject()
        .put("email", phoneLoginEmail(normalized))
        .put("password", password)
        .put("returnSecureToken", true)
    val result = firebasePost("https://identitytoolkit.googleapis.com/v1/accounts:$action?key=$FIREBASE_API_KEY", body)
    return LoginSession(normalized, result.getString("idToken"), result.getString("refreshToken"), result.getString("localId"))
}

private fun refreshSession(phone: String, refreshToken: String): LoginSession {
    val connection = (URL("https://securetoken.googleapis.com/v1/token?key=$FIREBASE_API_KEY").openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"
        connectTimeout = 15000
        readTimeout = 15000
        doOutput = true
        setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
    }
    return try {
        val body = "grant_type=refresh_token&refresh_token=" + java.net.URLEncoder.encode(refreshToken, "UTF-8")
        connection.outputStream.bufferedWriter().use { it.write(body) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val json = JSONObject(stream.bufferedReader().use { it.readText() })
        if (connection.responseCode !in 200..299) throw IllegalStateException("نشست قبلی منقضی شده است؛ دوباره وارد شوید.")
        LoginSession(phone, json.getString("id_token"), json.getString("refresh_token"), json.getString("user_id"))
    } finally {
        connection.disconnect()
    }
}

private fun saveSession(context: android.content.Context, session: LoginSession) {
    context.getSharedPreferences(AUTH_PREFS, android.content.Context.MODE_PRIVATE).edit()
        .putString("phone", session.phone)
        .putString("refreshToken", session.refreshToken)
        .apply()
}

private fun clearSession(context: android.content.Context) {
    context.getSharedPreferences(AUTH_PREFS, android.content.Context.MODE_PRIVATE).edit().clear().apply()
}

private const val FIREBASE_PROJECT_ID = "mafia-online-2b4d6"
private const val FIREBASE_BUCKET = "mafia-online-2b4d6.firebasestorage.app"

private fun firestoreCall(method: String, documentPath: String, token: String, body: JSONObject? = null): JSONObject {
    val mask = if (method == "PATCH" && body?.optJSONObject("fields") != null) {
        body.optJSONObject("fields")!!.keys().asSequence()
            .joinToString("&") { "updateMask.fieldPaths=" + java.net.URLEncoder.encode(it, "UTF-8") }
    } else ""
    val query = if (mask.isBlank()) "key=$FIREBASE_API_KEY" else "$mask&key=$FIREBASE_API_KEY"
    val url = URL("https://firestore.googleapis.com/v1/projects/$FIREBASE_PROJECT_ID/databases/(default)/documents/$documentPath?$query")
    val connection = (url.openConnection() as HttpURLConnection).apply {
        requestMethod = method
        connectTimeout = 15000
        readTimeout = 15000
        setRequestProperty("Authorization", "Bearer $token")
        setRequestProperty("Content-Type", "application/json")
        if (body != null) doOutput = true
    }
    return try {
        if (body != null) connection.outputStream.bufferedWriter().use { it.write(body.toString()) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream?.bufferedReader()?.use { it.readText() } ?: "{}"
        if (connection.responseCode !in 200..299) throw IllegalStateException("ذخیره اطلاعات آنلاین ناموفق بود: $text")
        if (text.isBlank()) JSONObject() else JSONObject(text)
    } finally { connection.disconnect() }
}

private fun firestoreString(value: String) = JSONObject().put("stringValue", value)

private fun saveCloudProfile(session: LoginSession, firstName: String, lastName: String, nickname: String, birthDate: String, email: String, inviteCode: String, avatarUrl: String = "", registerInviteCode: Boolean = true) {
    val fields = JSONObject()
        .put("phone", firestoreString(session.phone))
        .put("firstName", firestoreString(firstName))
        .put("lastName", firestoreString(lastName))
        .put("nickname", firestoreString(nickname))
        .put("birthDate", firestoreString(birthDate))
        .put("email", firestoreString(email))
        .put("inviteCode", firestoreString(inviteCode))
        .put("avatarUrl", firestoreString(avatarUrl))
    firestoreCall("PATCH", "users/${session.uid}", session.idToken, JSONObject().put("fields", fields))
    val publicFields = JSONObject().put("nickname", firestoreString(nickname)).put("avatarUrl", firestoreString(avatarUrl))
    firestoreCall("PATCH", "publicProfiles/${session.uid}", session.idToken, JSONObject().put("fields", publicFields))
    if (registerInviteCode && inviteCode.isNotBlank()) {
        val codeFields = JSONObject().put("uid", firestoreString(session.uid))
        firestoreCall("PATCH", "inviteCodes/$inviteCode", session.idToken, JSONObject().put("fields", codeFields))
    }
}

private fun syncCloudProfileToLocal(session: LoginSession, context: android.content.Context) {
    val doc = firestoreCall("GET", "users/${session.uid}", session.idToken)
    val fields = doc.optJSONObject("fields") ?: return
    fun value(key: String) = fields.optJSONObject(key)?.optString("stringValue", "") ?: ""
    val prefs = context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
    prefs.edit()
        .putString("firstName_" + session.phone, value("firstName"))
        .putString("lastName_" + session.phone, value("lastName"))
        .putString("nickname_" + session.phone, value("nickname"))
        .putString("birthDate_" + session.phone, value("birthDate"))
        .putString("email_" + session.phone, value("email"))
        .putString("inviteCode_" + session.phone, value("inviteCode"))
        .putString("avatarUrl_" + session.phone, value("avatarUrl"))
        .putInt("coins_" + session.phone, fields.optJSONObject("coins")?.optString("integerValue", "0")?.toIntOrNull() ?: 0)
        .apply()
}


private fun redeemReferral(session: LoginSession, code: String, context: android.content.Context) {
    val connection = (URL("https://mafia-online-ai.erfanforozanfar.workers.dev/referral/redeem").openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"
        connectTimeout = 20000
        readTimeout = 20000
        doOutput = true
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
        setRequestProperty("Content-Type", "application/json")
    }
    try {
        connection.outputStream.bufferedWriter().use { it.write(JSONObject().put("code", code).toString()) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream.bufferedReader().use { it.readText() }
        if (connection.responseCode !in 200..299) throw IllegalStateException(text)
        val result = JSONObject(text)
        context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE).edit()
            .putInt("coins_" + session.phone, result.optInt("newUserCoins", 500))
            .putString("usedInvite_" + session.phone, code)
            .putString("referralStatus_" + session.phone, "پاداش دعوت ثبت شد")
            .apply()
    } finally { connection.disconnect() }
}

private fun uploadProfilePhoto(context: android.content.Context, session: LoginSession, uri: android.net.Uri): String {
    val bitmap = context.contentResolver.openInputStream(uri)?.use { android.graphics.BitmapFactory.decodeStream(it) }
        ?: throw IllegalStateException("خواندن عکس انتخاب‌شده ممکن نیست.")
    val output = java.io.ByteArrayOutputStream()
    bitmap.compress(android.graphics.Bitmap.CompressFormat.JPEG, 85, output)
    val bytes = output.toByteArray()
    if (bytes.size > 5 * 1024 * 1024) throw IllegalStateException("حجم عکس باید کمتر از ۵ مگابایت باشد.")
    val objectName = java.net.URLEncoder.encode("avatars/${session.uid}.jpg", "UTF-8")
    val url = URL("https://firebasestorage.googleapis.com/v0/b/$FIREBASE_BUCKET/o?uploadType=media&name=$objectName")
    val connection = (url.openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"
        connectTimeout = 20000
        readTimeout = 20000
        doOutput = true
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
        setRequestProperty("Content-Type", "image/jpeg")
    }
    val result = try {
        connection.outputStream.use { it.write(bytes) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream.bufferedReader().use { it.readText() }
        if (connection.responseCode !in 200..299) throw IllegalStateException("بارگذاری عکس ناموفق بود: $text")
        JSONObject(text)
    } finally { connection.disconnect() }
    val token = result.optString("downloadTokens")
    if (token.isBlank()) throw IllegalStateException("لینک دریافت عکس از فضای ابری ساخته نشد.")
    return "https://firebasestorage.googleapis.com/v0/b/$FIREBASE_BUCKET/o/$objectName?alt=media&token=$token"
}



data class GalleryPhoto(val id: String, val uid: String, val url: String)

private fun uploadGalleryPhoto(context: android.content.Context, session: LoginSession, uri: android.net.Uri, photoId: String): String {
    val bitmap = context.contentResolver.openInputStream(uri)?.use { android.graphics.BitmapFactory.decodeStream(it) }
        ?: throw IllegalStateException("خواندن عکس ممکن نیست.")
    val output = java.io.ByteArrayOutputStream()
    bitmap.compress(android.graphics.Bitmap.CompressFormat.JPEG, 85, output)
    val bytes = output.toByteArray()
    if (bytes.size > 5 * 1024 * 1024) throw IllegalStateException("حجم هر عکس باید کمتر از ۵ مگابایت باشد.")
    val objectPath = "user-galleries/${session.uid}/$photoId.jpg"
    val encodedPath = java.net.URLEncoder.encode(objectPath, "UTF-8")
    val connection = (URL("https://firebasestorage.googleapis.com/v0/b/$FIREBASE_BUCKET/o?uploadType=media&name=$encodedPath").openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"; connectTimeout = 20000; readTimeout = 20000; doOutput = true
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
        setRequestProperty("Content-Type", "image/jpeg")
    }
    val result = try {
        connection.outputStream.use { it.write(bytes) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val body = stream.bufferedReader().use { it.readText() }
        if (connection.responseCode !in 200..299) throw IllegalStateException("بارگذاری عکس ناموفق بود: $body")
        JSONObject(body)
    } finally { connection.disconnect() }
    val token = result.optString("downloadTokens")
    if (token.isBlank()) throw IllegalStateException("لینک عکس ساخته نشد.")
    val downloadUrl = "https://firebasestorage.googleapis.com/v0/b/$FIREBASE_BUCKET/o/$encodedPath?alt=media&token=$token"
    val fields = JSONObject().put("uid", firestoreString(session.uid)).put("url", firestoreString(downloadUrl))
        .put("photoId", firestoreString(photoId)).put("createdAt", firestoreString(java.time.Instant.now().toString()))
    firestoreCall("PATCH", "publicGallery/${session.uid}_$photoId", session.idToken, JSONObject().put("fields", fields))
    return downloadUrl
}

private fun fetchPublicGallery(session: LoginSession): List<GalleryPhoto> {
    val doc = firestoreCall("GET", "publicGallery", session.idToken)
    val docs = doc.optJSONArray("documents") ?: org.json.JSONArray()
    return (0 until docs.length()).mapNotNull { i ->
        val item = docs.optJSONObject(i) ?: return@mapNotNull null
        val f = item.optJSONObject("fields") ?: return@mapNotNull null
        val uid = f.optJSONObject("uid")?.optString("stringValue", "") ?: ""
        val url = f.optJSONObject("url")?.optString("stringValue", "") ?: ""
        val id = f.optJSONObject("photoId")?.optString("stringValue", "") ?: ""
        if (uid.isBlank() || url.isBlank()) null else GalleryPhoto(id, uid, url)
    }
}

@Composable
private fun GalleryPhotoTile(photo: GalleryPhoto) {
    var bitmap by remember(photo.url) { mutableStateOf<androidx.compose.ui.graphics.ImageBitmap?>(null) }
    LaunchedEffect(photo.url) {
        bitmap = withContext(Dispatchers.IO) {
            try { android.graphics.BitmapFactory.decodeStream(URL(photo.url).openStream())?.asImageBitmap() }
            catch (_: Exception) { null }
        }
    }
    Card(colors = CardDefaults.cardColors(containerColor = SurfaceDark), shape = RoundedCornerShape(14.dp)) {
        Column(Modifier.padding(8.dp)) {
            if (bitmap != null) Image(bitmap = bitmap!!, contentDescription = "عکس گالری کاربر", modifier = Modifier.fillMaxWidth().height(150.dp), contentScale = ContentScale.Crop)
            else Box(Modifier.fillMaxWidth().height(150.dp), contentAlignment = androidx.compose.ui.Alignment.Center) { CircularProgressIndicator(color = Neon) }
            Text("کاربر: ${photo.uid.take(8)}", color = White, fontSize = 11.sp)
        }
    }
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MafiaApp() }
    }
}

@Composable
fun MafiaApp() {
    val context = androidx.compose.ui.platform.LocalContext.current
    var session by remember { mutableStateOf<LoginSession?>(null) }
    var checkingSession by remember { mutableStateOf(true) }
    var page by remember { mutableStateOf("خانه") }
    var settings by remember { mutableStateOf(AppSettings()) }
    var accent by remember { mutableStateOf(Neon) }

    LaunchedEffect(Unit) {
        Thread {
            val prefs = context.getSharedPreferences(AUTH_PREFS, android.content.Context.MODE_PRIVATE)
            val phone = prefs.getString("phone", null)
            val refresh = prefs.getString("refreshToken", null)
            val restored = if (phone != null && refresh != null) try { refreshSession(phone, refresh) } catch (_: Exception) { null } else null
            if (restored != null) saveSession(context, restored) else if (phone != null) clearSession(context)
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                session = restored
                checkingSession = false
            }
        }.start()

        Thread {
            val loaded = try { fetchAppSettings() } catch (_: Exception) { null }
            if (loaded != null) {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    settings = loaded
                    accent = try { Color(AndroidColor.parseColor(loaded.primaryColor)) } catch (_: Exception) { Neon }
                }
            }
        }.start()
    }

    if (checkingSession) {
        CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
            Box(Modifier.fillMaxSize(), contentAlignment = androidx.compose.ui.Alignment.Center) {
                CircularProgressIndicator(color = Neon)
            }
        }
        return
    }

    if (!settings.appEnabled) {
        MaintenancePage(settings.maintenanceMessage)
        return
    }

    if (session == null) {
        AuthPage(accent = accent) { result ->
            saveSession(context, result)
            session = result
        }
        return
    }

    val navDefinitions = mapOf(
        "home" to Triple("خانه", settings.navHomeLabel, settings.navHomeIcon),
        "game" to Triple("بازی", settings.navGameLabel, settings.navGameIcon),
        "chat" to Triple("چت", settings.navChatLabel, settings.navChatIcon),
        "shop" to Triple("فروشگاه", settings.navShopLabel, settings.navShopIcon)
    )
    val navigationItems = settings.navOrder.split(",").map { it.trim() }
        .filter { it in navDefinitions.keys }
        .distinct()
        .let { ordered -> (ordered + navDefinitions.keys.filterNot { it in ordered }).distinct() }
        .filter { key -> key != "chat" || settings.showChat }
        .filter { key -> key != "shop" || settings.showShop }
        .mapNotNull { navDefinitions[it] }

    if (page == "چت" && !settings.showChat) page = "خانه"
    if (page == "فروشگاه" && !settings.showShop) page = "خانه"

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Scaffold(
            containerColor = Background,
            bottomBar = {
                Surface(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 20.dp, vertical = 12.dp)
                        .border(1.dp, Color(0x667F55A8), RoundedCornerShape(36.dp)),
                    color = Color(0xE6100B19),
                    shape = RoundedCornerShape(36.dp),
                    shadowElevation = 24.dp
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth().height(82.dp).padding(horizontal = 12.dp),
                        horizontalArrangement = Arrangement.SpaceAround,
                        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                    ) {
                        navigationItems.forEach { item ->
                            val (route, label, icon) = item
                            val selected = page == route
                            Column(
                                modifier = Modifier.width(62.dp).fillMaxHeight()
                                    .clickable { page = route },
                                horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.Center
                            ) {
                                Box(
                                    modifier = Modifier
                                        .size(if (selected) 58.dp else 48.dp)
                                        .clip(androidx.compose.foundation.shape.CircleShape)
                                        .background(
                                            if (selected) androidx.compose.ui.graphics.Brush.radialGradient(
                                                listOf(Color(0xFFCE9BFF), accent, Color(0xFF4A1A78))
                                            ) else androidx.compose.ui.graphics.Brush.linearGradient(
                                                listOf(Color(0xFF39294B).copy(alpha = 0.72f), Color(0xFF171020).copy(alpha = 0.88f))
                                            )
                                        )
                                        .border(
                                            width = if (selected) 2.dp else 1.dp,
                                            color = if (selected) Color(0xFFF0D7FF) else Color(0x667D5A9A),
                                            shape = androidx.compose.foundation.shape.CircleShape
                                        ),
                                    contentAlignment = androidx.compose.ui.Alignment.Center
                                ) {
                                    Text(icon, color = Color.White, fontSize = if (selected) 28.sp else 23.sp,
                                        fontWeight = FontWeight.Bold)
                                }
                                Spacer(Modifier.height(4.dp))
                                Text(label, color = if (selected) Color(0xFFE8C5FF) else White.copy(alpha = 0.72f),
                                    fontSize = 10.sp, fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium,
                                    maxLines = 1)
                                Box(
                                    Modifier.size(if (selected) 5.dp else 3.dp)
                                        .clip(androidx.compose.foundation.shape.CircleShape)
                                        .background(if (selected) Color(0xFFE8C5FF) else Color.Transparent)
                                )
                            }
                        }
                    }
                }
            }
        ) { padding ->
            Column(
                modifier = Modifier.fillMaxSize().padding(padding).padding(horizontal = 16.dp, vertical = 8.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                ) {
                    Text("MAFIA ONLINE", color = Neon.copy(alpha = 0.78f),
                        fontSize = 11.sp, fontWeight = FontWeight.Bold)
                    Surface(
                        modifier = Modifier.size(46.dp).clickable { page = "پروفایل" },
                        shape = androidx.compose.foundation.shape.CircleShape,
                        color = Color(0xAA8B45C5),
                        border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.8f)),
                        shadowElevation = 10.dp
                    ) {
                        Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                            Text("👤", fontSize = 23.sp)
                        }
                    }
                }
                when (page) {
                    "خانه" -> HomePage(settings) { page = it }
                    "بازی" -> RoomsPage(session!!, context, settings)
                    "چت" -> ChatPage()
                    "فروشگاه" -> ShopPage()
                    "پروفایل" -> ProfilePage(session!!, context) {
                        clearSession(context)
                        session = null
                    }
                }
            }
        }
    }
}

@Composable
fun MaintenancePage(message: String) {
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Box(Modifier.fillMaxSize().background(Background).padding(28.dp), contentAlignment = androidx.compose.ui.Alignment.Center) {
            Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = Color(0xFF191225)),
                border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.55f))) {
                Column(Modifier.fillMaxWidth().padding(28.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                    Text("♠", color = Gold, fontSize = 42.sp, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.height(14.dp))
                    Text("Mafia Online", color = White, fontSize = 24.sp, fontWeight = FontWeight.ExtraBold)
                    Spacer(Modifier.height(10.dp))
                    Text("برنامه موقتاً در دسترس نیست", color = Neon, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.height(8.dp))
                    Text(message, color = White.copy(alpha = 0.75f), fontSize = 13.sp, textAlign = TextAlign.Center)
                }
            }
        }
    }
}

@Composable
fun AuthPage(accent: Color, onAuthenticate: (LoginSession) -> Unit) {
    var firstName by remember { mutableStateOf("") }
    var lastName by remember { mutableStateOf("") }
    var nickname by remember { mutableStateOf("") }
    var birthDate by remember { mutableStateOf("") }
    var referralCode by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var confirmPassword by remember { mutableStateOf("") }
    var createAccount by remember { mutableStateOf(true) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var selectedPhotoUri by remember { mutableStateOf<android.net.Uri?>(null) }
    var selectedPhoto by remember { mutableStateOf<androidx.compose.ui.graphics.ImageBitmap?>(null) }
    val context = androidx.compose.ui.platform.LocalContext.current

    val photoPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri != null) {
            try {
                context.contentResolver.takePersistableUriPermission(
                    uri, android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION
                )
            } catch (_: Exception) { }
            selectedPhotoUri = uri
            selectedPhoto = try {
                context.contentResolver.openInputStream(uri)?.use {
                    android.graphics.BitmapFactory.decodeStream(it)?.asImageBitmap()
                }
            } catch (_: Exception) { null }
            error = if (selectedPhoto == null) "خواندن تصویر انتخاب‌شده ممکن نیست." else ""
        }
    }

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Box(
            Modifier.fillMaxSize()
                .background(
                    androidx.compose.ui.graphics.Brush.verticalGradient(
                        listOf(Color(0xFF080410), Color(0xFF160824), Color(0xFF090510))
                    )
                )
                .windowInsetsPadding(WindowInsets.safeDrawing)
        ) {
            Box(
                Modifier.align(androidx.compose.ui.Alignment.TopCenter)
                    .size(300.dp)
                    .offset(y = (-150).dp)
                    .background(
                        androidx.compose.ui.graphics.Brush.radialGradient(
                            listOf(Color(0xAA8B35F4), Color.Transparent)
                        )
                    )
            )

            Column(
                modifier = Modifier.fillMaxSize()
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 22.dp, vertical = 18.dp),
                horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally
            ) {
                Spacer(Modifier.height(8.dp))
                Text("MAFIA", color = Color(0xFFF4E9FF), fontSize = 42.sp,
                    fontWeight = FontWeight.Black, letterSpacing = 4.sp)
                Text("ONLINE", color = Color(0xFFC16BFF), fontSize = 24.sp,
                    fontWeight = FontWeight.ExtraBold, letterSpacing = 6.sp)
                Text("به دنیای مافیا خوش آمدید", color = Color(0xFFD8C5EA),
                    fontSize = 13.sp, modifier = Modifier.padding(top = 5.dp, bottom = 18.dp))

                Surface(
                    modifier = Modifier.fillMaxWidth()
                        .border(1.dp, Color(0x887D43B5), RoundedCornerShape(28.dp)),
                    shape = RoundedCornerShape(28.dp), color = Color(0xCC120B1D),
                    shadowElevation = 18.dp
                ) {
                    Column(
                        modifier = Modifier.padding(horizontal = 18.dp, vertical = 20.dp),
                        horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth()
                                .background(Color(0xFF090611), RoundedCornerShape(18.dp))
                                .padding(4.dp),
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            listOf(true to "ثبت نام", false to "ورود به حساب").forEach { (register, label) ->
                                val active = createAccount == register
                                Surface(
                                    modifier = Modifier.weight(1f).height(44.dp).clickable {
                                        createAccount = register
                                        error = ""
                                    },
                                    shape = RoundedCornerShape(14.dp),
                                    color = if (active) Color(0xFF812DE0) else Color.Transparent,
                                    border = if (active) androidx.compose.foundation.BorderStroke(
                                        1.dp, Color(0xFFE0B9FF)
                                    ) else null,
                                    shadowElevation = if (active) 8.dp else 0.dp
                                ) {
                                    Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                                        Text(label,
                                            color = if (active) Color.White else Color(0xFFD7C5E7),
                                            fontSize = 14.sp, fontWeight = FontWeight.Bold)
                                    }
                                }
                            }
                        }

                        if (createAccount) {
                            Spacer(Modifier.height(18.dp))
                            Surface(
                                modifier = Modifier.size(104.dp).clickable {
                                    photoPicker.launch(arrayOf("image/*"))
                                },
                                shape = androidx.compose.foundation.shape.CircleShape,
                                color = Color(0xFF26143B),
                                border = androidx.compose.foundation.BorderStroke(2.dp, Color(0xFFC06AFF)),
                                shadowElevation = 12.dp
                            ) {
                                Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                                    if (selectedPhoto != null) {
                                        Image(
                                            bitmap = selectedPhoto!!,
                                            contentDescription = "عکس پروفایل انتخاب‌شده",
                                            modifier = Modifier.fillMaxSize()
                                                .clip(androidx.compose.foundation.shape.CircleShape),
                                            contentScale = ContentScale.Crop
                                        )
                                    } else Text("👤", fontSize = 42.sp)
                                    Box(
                                        Modifier.align(androidx.compose.ui.Alignment.BottomEnd)
                                            .size(32.dp)
                                            .background(Color(0xFF9B35F1), androidx.compose.foundation.shape.CircleShape)
                                            .border(1.dp, Color.White, androidx.compose.foundation.shape.CircleShape),
                                        contentAlignment = androidx.compose.ui.Alignment.Center
                                    ) { Text("＋", color = Color.White, fontSize = 20.sp, fontWeight = FontWeight.Bold) }
                                }
                            }
                            Text(
                                if (selectedPhotoUri == null) "انتخاب عکس پروفایل از گالری" else "تغییر عکس پروفایل",
                                color = Color(0xFFD8B8F4), fontSize = 12.sp,
                                modifier = Modifier.padding(top = 8.dp, bottom = 12.dp)
                                    .clickable { photoPicker.launch(arrayOf("image/*")) }
                            )
                            AuthGlassField(firstName, { firstName = it; error = "" }, "نام", false)
                            Spacer(Modifier.height(10.dp))
                            AuthGlassField(lastName, { lastName = it; error = "" }, "نام خانوادگی", false)
                            Spacer(Modifier.height(10.dp))
                            AuthGlassField(nickname, { nickname = it; error = "" }, "نام مستعار", false)
                            Spacer(Modifier.height(10.dp))
                            AuthGlassField(birthDate, { birthDate = it; error = "" }, "تاریخ تولد (مثلاً ۱۳۸۰/۰۵/۲۱)", false)
                            Spacer(Modifier.height(10.dp))
                            AuthGlassField(referralCode, { referralCode = it.uppercase().filter { ch -> ch.isLetterOrDigit() }.take(10); error = "" }, "کد معرف (اختیاری)", false)
                            Spacer(Modifier.height(10.dp))
                        }

                        AuthGlassField(phone, { phone = it; error = "" }, "شماره موبایل", false, true)
                        Spacer(Modifier.height(10.dp))
                        AuthGlassField(password, { password = it; error = "" }, "رمز عبور", true)
                        if (createAccount) {
                            Spacer(Modifier.height(10.dp))
                            AuthGlassField(confirmPassword, { confirmPassword = it; error = "" }, "تکرار رمز عبور", true)
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                            ) {
                                Text("✓", color = Color(0xFFDA9BFF), fontSize = 16.sp)
                                Text("با ثبت نام، قوانین بازی را می‌پذیرم.",
                                    color = Color(0xFFCAB6D9), fontSize = 11.sp,
                                    modifier = Modifier.padding(start = 6.dp))
                            }
                        }

                        if (error.isNotBlank()) {
                            Text(error, color = Color(0xFFFF9DAF), fontSize = 12.sp,
                                modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                                textAlign = TextAlign.Center)
                        }

                        Button(
                            onClick = {
                                if (busy) return@Button
                                when {
                                    phone.isBlank() -> error = "شماره موبایل را وارد کنید."
                                    password.length < 6 -> error = "رمز عبور باید حداقل ۶ کاراکتر باشد."
                                    createAccount && firstName.isBlank() -> error = "نام را وارد کنید."
                                    createAccount && lastName.isBlank() -> error = "نام خانوادگی را وارد کنید."
                                    createAccount && nickname.isBlank() -> error = "نام مستعار را وارد کنید."
                                    createAccount && birthDate.isBlank() -> error = "تاریخ تولد را وارد کنید."
                                    createAccount && password != confirmPassword -> error = "تکرار رمز عبور یکسان نیست."
                                    else -> {
                                        busy = true
                                        error = ""
                                        Thread {
                                            try {
                                                val result = createOrLogin(phone, password, createAccount)
                                                if (createAccount) {
                                                    val generatedCode = "MF" + java.util.UUID.randomUUID()
                                                        .toString().replace("-", "").take(8).uppercase()
                                                    val profileEmail = phoneLoginEmail(result.phone)
                                                    var avatarUrl = ""
                                                    selectedPhotoUri?.let { uri ->
                                                        try { avatarUrl = uploadProfilePhoto(context, result, uri) }
                                                        catch (_: Exception) { avatarUrl = "" }
                                                    }
                                                    val prefs = context.getSharedPreferences(
                                                        "mafia_profile", android.content.Context.MODE_PRIVATE)
                                                    prefs.edit()
                                                        .putString("firstName_" + result.phone, firstName.trim())
                                                        .putString("lastName_" + result.phone, lastName.trim())
                                                        .putString("nickname_" + result.phone, nickname.trim())
                                                        .putString("birthDate_" + result.phone, birthDate.trim())
                                                        .putString("email_" + result.phone, profileEmail)
                                                        .putString("inviteCode_" + result.phone, generatedCode)
                                                        .putString("avatarUrl_" + result.phone, avatarUrl)
                                                        .putString("photoUri_" + result.phone, selectedPhotoUri?.toString() ?: "")
                                                        .putInt("coins_" + result.phone, 0)
                                                        .apply()
                                                    saveCloudProfile(
                                                        result, firstName.trim(), lastName.trim(), nickname.trim(),
                                                        birthDate.trim(), profileEmail, generatedCode, avatarUrl)
                                                    if (referralCode.isNotBlank()) {
                                                        try { redeemReferral(result, referralCode, context) }
                                                        catch (referralError: Exception) {
                                                            prefs.edit().putString("referralStatus_" + result.phone,
                                                                referralError.message ?: "کد معرف ثبت نشد.").apply()
                                                        }
                                                    }
                                                } else {
                                                    try { syncCloudProfileToLocal(result, context) }
                                                    catch (_: Exception) { }
                                                }
                                                android.os.Handler(android.os.Looper.getMainLooper()).post {
                                                    busy = false
                                                    onAuthenticate(result)
                                                }
                                            } catch (e: Exception) {
                                                android.os.Handler(android.os.Looper.getMainLooper()).post {
                                                    busy = false
                                                    error = e.message ?: "ورود انجام نشد؛ دوباره تلاش کنید."
                                                }
                                            }
                                        }.start()
                                    }
                                }
                            },
                            enabled = !busy,
                            modifier = Modifier.fillMaxWidth().height(54.dp).padding(top = 8.dp),
                            shape = RoundedCornerShape(18.dp),
                            colors = ButtonDefaults.buttonColors(
                                containerColor = Color(0xFF862DE5), contentColor = Color.White,
                                disabledContainerColor = Color(0xFF51266F)),
                            elevation = ButtonDefaults.buttonElevation(defaultElevation = 10.dp)
                        ) {
                            if (busy) CircularProgressIndicator(
                                modifier = Modifier.size(20.dp), color = Color.White, strokeWidth = 2.dp)
                            else Text(if (createAccount) "ساخت حساب کاربری" else "ورود به حساب",
                                fontSize = 15.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
                Text(
                    if (createAccount) "حساب کاربری دارید؟ وارد شوید" else "حساب ندارید؟ ثبت نام کنید",
                    color = Color(0xFFD6B7F1), fontSize = 12.sp,
                    modifier = Modifier.padding(top = 16.dp).clickable {
                        createAccount = !createAccount
                        error = ""
                    }
                )
                Spacer(Modifier.height(24.dp))
            }
        }
    }
}

@Composable
private fun AuthGlassField(
    value: String,
    onValueChange: (String) -> Unit,
    label: String,
    secret: Boolean,
    phone: Boolean = false
) {
    OutlinedTextField(
        value = value, onValueChange = onValueChange,
        modifier = Modifier.fillMaxWidth(), label = { Text(label) }, singleLine = true,
        textStyle = TextStyle(color = Color(0xFFF4E9FF), textAlign = TextAlign.Right, fontSize = 14.sp),
        visualTransformation = if (secret)
            androidx.compose.ui.text.input.PasswordVisualTransformation()
        else androidx.compose.ui.text.input.VisualTransformation.None,
        keyboardOptions = androidx.compose.foundation.text.KeyboardOptions(
            keyboardType = if (phone) androidx.compose.ui.text.input.KeyboardType.Phone
            else androidx.compose.ui.text.input.KeyboardType.Text),
        shape = RoundedCornerShape(15.dp),
        colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = Color(0xFFC16BFF), unfocusedBorderColor = Color(0xFF62427D),
            focusedLabelColor = Color(0xFFD7A1FF), unfocusedLabelColor = Color(0xFFBDA9CE),
            focusedTextColor = Color(0xFFF4E9FF), unfocusedTextColor = Color(0xFFF4E9FF),
            cursorColor = Color(0xFFD7A1FF))
    )
}

@Composable
fun Header(title: String) {
    Column(Modifier.fillMaxWidth().padding(vertical = 12.dp)) {
        Text("MAFIA ONLINE", color = Neon.copy(alpha = 0.78f), fontSize = 10.sp, fontWeight = FontWeight.Bold)
        Text(title, color = White, fontSize = 25.sp, fontWeight = FontWeight.ExtraBold)
    }
}

@Composable
fun GameCard(title: String, description: String, onClick: () -> Unit = {}) {
    Card(
        onClick = onClick, modifier = Modifier.fillMaxWidth().padding(vertical = 7.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFF191225)),
        shape = RoundedCornerShape(20.dp),
        border = androidx.compose.foundation.BorderStroke(1.dp, Purple.copy(alpha = 0.38f))
    ) {
        Row(Modifier.fillMaxWidth().padding(horizontal = 18.dp, vertical = 17.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(title, color = Neon, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(6.dp))
                Text(description, color = White.copy(alpha = 0.78f), fontSize = 13.sp)
            }
            Text("›", color = Gold, fontSize = 30.sp, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
fun HomePage(settings: AppSettings, onNavigate: (String) -> Unit) {
    Column(
        Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(bottom = 12.dp)
    ) {
        Card(
            modifier = Modifier.fillMaxWidth().padding(bottom = 18.dp),
            shape = RoundedCornerShape(28.dp),
            colors = CardDefaults.cardColors(containerColor = Color(0xFF28133F)),
            border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.65f))
        ) {
            Column(Modifier.fillMaxWidth().padding(22.dp)) {
                Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Surface(color = Gold.copy(alpha = 0.16f), shape = RoundedCornerShape(50.dp)) {
                        Text("♛  MAFIA ONLINE", color = Gold, fontSize = 11.sp, fontWeight = FontWeight.Bold,
                            modifier = Modifier.padding(horizontal = 12.dp, vertical = 7.dp))
                    }
                    Spacer(Modifier.weight(1f))
                    Text("● آنلاین", color = Neon, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                }
                Spacer(Modifier.height(20.dp))
                Text(settings.announcement, color = White, fontSize = 25.sp, fontWeight = FontWeight.ExtraBold)
                Spacer(Modifier.height(8.dp))
                Text("نقش خودت را پیدا کن، دوستانت را جمع کن و هوشمندانه بازی کن.",
                    color = White.copy(alpha = 0.76f), fontSize = 13.sp, lineHeight = 21.sp)
                Spacer(Modifier.height(20.dp))
                Button(
                    onClick = { onNavigate("بازی") },
                    modifier = Modifier.fillMaxWidth().height(52.dp),
                    shape = RoundedCornerShape(17.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = Purple)
                ) {
                    Text("ورود به اتاق‌های بازی  ›", color = White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                }
            }
        }

        Row(
            Modifier.fillMaxWidth().padding(bottom = 8.dp),
            verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
        ) {
            Text("دسترسی سریع", color = White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.weight(1f))
            Text("MAFIA HUB", color = Neon.copy(alpha = 0.75f), fontSize = 10.sp, fontWeight = FontWeight.Bold)
        }

        Row(Modifier.fillMaxWidth()) {
            Card(
                onClick = { onNavigate("بازی") },
                modifier = Modifier.weight(1f).padding(end = 6.dp),
                shape = RoundedCornerShape(22.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFF1E1730)),
                border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.35f))
            ) {
                Column(Modifier.fillMaxWidth().padding(16.dp)) {
                    Text("🎮", fontSize = 28.sp)
                    Spacer(Modifier.height(12.dp))
                    Text("اتاق‌های بازی", color = White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                    Text("ساخت یا ورود به بازی", color = White.copy(alpha = 0.65f), fontSize = 11.sp)
                }
            }
            Card(
                onClick = { onNavigate("پروفایل") },
                modifier = Modifier.weight(1f).padding(start = 6.dp),
                shape = RoundedCornerShape(22.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFF1E1730)),
                border = androidx.compose.foundation.BorderStroke(1.dp, Gold.copy(alpha = 0.30f))
            ) {
                Column(Modifier.fillMaxWidth().padding(16.dp)) {
                    Text("👤", fontSize = 28.sp)
                    Spacer(Modifier.height(12.dp))
                    Text("پروفایل من", color = White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                    Text("حساب و گالری شخصی", color = White.copy(alpha = 0.65f), fontSize = 11.sp)
                }
            }
        }

        if (settings.showChat || settings.showShop) {
            Row(Modifier.fillMaxWidth().padding(top = 12.dp)) {
                if (settings.showChat) {
                    Card(
                        onClick = { onNavigate("چت") },
                        modifier = Modifier.weight(1f).padding(end = if (settings.showShop) 6.dp else 0.dp),
                        shape = RoundedCornerShape(22.dp),
                        colors = CardDefaults.cardColors(containerColor = Color(0xFF1E1730)),
                        border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.25f))
                    ) {
                        Column(Modifier.fillMaxWidth().padding(16.dp)) {
                            Text("💬", fontSize = 28.sp)
                            Spacer(Modifier.height(12.dp))
                            Text("دوستان و چت", color = White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                            Text("پیام و گفت‌وگو", color = White.copy(alpha = 0.65f), fontSize = 11.sp)
                        }
                    }
                }
                if (settings.showShop) {
                    Card(
                        onClick = { onNavigate("فروشگاه") },
                        modifier = Modifier.weight(1f).padding(start = if (settings.showChat) 6.dp else 0.dp),
                        shape = RoundedCornerShape(22.dp),
                        colors = CardDefaults.cardColors(containerColor = Color(0xFF1E1730)),
                        border = androidx.compose.foundation.BorderStroke(1.dp, Gold.copy(alpha = 0.25f))
                    ) {
                        Column(Modifier.fillMaxWidth().padding(16.dp)) {
                            Text("🛍", fontSize = 28.sp)
                            Spacer(Modifier.height(12.dp))
                            Text("فروشگاه", color = White, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                            Text("آیتم‌ها و امکانات", color = White.copy(alpha = 0.65f), fontSize = 11.sp)
                        }
                    }
                }
            }
        }

        Spacer(Modifier.height(18.dp))
        Card(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(20.dp),
            colors = CardDefaults.cardColors(containerColor = Color(0xFF191225)),
            border = androidx.compose.foundation.BorderStroke(1.dp, Purple.copy(alpha = 0.30f))
        ) {
            Row(Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Text("♟", color = Gold, fontSize = 28.sp)
                Spacer(Modifier.width(12.dp))
                Column {
                    Text("قانون مافیا", color = White, fontSize = 14.sp, fontWeight = FontWeight.Bold)
                    Text("با دقت، منطق و همکاری تیمی برنده شو.", color = White.copy(alpha = 0.68f), fontSize = 11.sp)
                }
            }
        }
    }
}

data class OnlineRoom(
    val id: String,
    val name: String,
    val hostUid: String,
    val hostNickname: String,
    val capacity: Int,
    val players: List<String>,
    val status: String
) {
    val playerCount: Int get() = players.size
}

private const val ROOMS_API = "https://mafia-online-ai.erfanforozanfar.workers.dev"

private fun roomApiRequest(method: String, path: String, session: LoginSession, body: JSONObject? = null): JSONObject {
    val connection = (URL(ROOMS_API + path).openConnection() as HttpURLConnection).apply {
        requestMethod = method
        connectTimeout = 15000
        readTimeout = 15000
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
        setRequestProperty("Content-Type", "application/json")
        if (body != null) doOutput = true
    }
    return try {
        if (body != null) connection.outputStream.bufferedWriter().use { it.write(body.toString()) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream?.bufferedReader()?.use { it.readText() } ?: "{}"
        val json = JSONObject(text)
        if (connection.responseCode !in 200..299) {
            throw IllegalStateException(json.optString("error", "ارتباط با سرور اتاق‌ها ناموفق بود."))
        }
        json
    } finally { connection.disconnect() }
}

private fun parseOnlineRoom(json: JSONObject): OnlineRoom {
    val playersJson = json.optJSONArray("players") ?: org.json.JSONArray()
    val players = (0 until playersJson.length()).mapNotNull { playersJson.optString(it).takeIf { value -> value.isNotBlank() } }
    return OnlineRoom(
        id = json.optString("id"),
        name = json.optString("name", "اتاق مافیا"),
        hostUid = json.optString("hostUid"),
        hostNickname = json.optString("hostNickname", "بازیکن"),
        capacity = json.optInt("capacity", 10),
        players = players,
        status = json.optString("status", "waiting")
    )
}

@Composable
fun RoomsPage(session: LoginSession, context: android.content.Context, settings: AppSettings) {
    var rooms by remember { mutableStateOf<List<OnlineRoom>>(emptyList()) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var notice by remember { mutableStateOf("") }
    var showCreateDialog by remember { mutableStateOf(false) }
    var newRoomName by remember { mutableStateOf("") }
    var newRoomCapacity by remember { mutableStateOf(10) }
    var selectedRoom by remember { mutableStateOf<OnlineRoom?>(null) }

    fun refreshRooms() {
        Thread {
            try {
                val result = roomApiRequest("GET", "/rooms", session)
                val array = result.optJSONArray("rooms") ?: org.json.JSONArray()
                val loaded = (0 until array.length()).map { parseOnlineRoom(array.getJSONObject(it)) }
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    rooms = loaded
                    error = ""
                }
            } catch (e: Exception) {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    error = e.message ?: "دریافت اتاق‌ها ناموفق بود."
                }
            }
        }.start()
    }

    LaunchedEffect(session.uid) {
        while (true) {
            try {
                val result = withContext(Dispatchers.IO) { roomApiRequest("GET", "/rooms", session) }
                val array = result.optJSONArray("rooms") ?: org.json.JSONArray()
                rooms = (0 until array.length()).map { parseOnlineRoom(array.getJSONObject(it)) }
                error = ""
            } catch (e: Exception) {
                error = e.message ?: "اتصال به سرور اتاق‌ها برقرار نشد."
            }
            kotlinx.coroutines.delay(5000)
        }
    }

    fun performRoomAction(path: String, body: JSONObject? = null, successMessage: String) {
        if (busy) return
        busy = true
        error = ""
        Thread {
            try {
                roomApiRequest("POST", path, session, body)
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    busy = false
                    notice = successMessage
                    refreshRooms()
                }
            } catch (e: Exception) {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    busy = false
                    error = e.message ?: "عملیات اتاق ناموفق بود."
                }
            }
        }.start()
    }

    if (!settings.roomsEnabled) {
        Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(22.dp), colors = CardDefaults.cardColors(containerColor = Color(0xFF191225))) {
            Column(Modifier.fillMaxWidth().padding(24.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                Text("♟", fontSize = 38.sp, color = Neon)
                Spacer(Modifier.height(10.dp))
                Text("اتاق‌های بازی غیرفعال هستند", color = White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                Text("مدیر برنامه دسترسی به بخش بازی را موقتاً بسته است.", color = White.copy(alpha = 0.7f), fontSize = 12.sp)
            }
        }
        return
    }

    Column(
        Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(bottom = 14.dp)
    ) {
        Card(
            modifier = Modifier.fillMaxWidth().padding(bottom = 16.dp),
            shape = RoundedCornerShape(26.dp),
            colors = CardDefaults.cardColors(containerColor = Color(0xFF28133F)),
            border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.55f))
        ) {
            Column(Modifier.fillMaxWidth().padding(20.dp)) {
                Text("♟  MAFIA ARENA", color = Gold, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(9.dp))
                Text("اتاق‌های آنلاین مافیا", color = White, fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
                Spacer(Modifier.height(6.dp))
                Text("اتاق بساز، دوستانت را دعوت کن یا به یک بازی بپیوند.",
                    color = White.copy(alpha = 0.72f), fontSize = 12.sp)
                Spacer(Modifier.height(15.dp))
                Button(
                    onClick = { showCreateDialog = true; notice = ""; error = "" },
                    enabled = !busy && settings.allowRoomCreation,
                    modifier = Modifier.fillMaxWidth().height(50.dp),
                    shape = RoundedCornerShape(16.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = Purple)
                ) {
                    Text(if (settings.allowRoomCreation) "＋  ساخت اتاق جدید" else "ساخت اتاق غیرفعال است", color = White, fontWeight = FontWeight.Bold)
                }
            }
        }

        Row(Modifier.fillMaxWidth().padding(bottom = 10.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Text("اتاق‌های فعال", color = White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.weight(1f))
            Text("${rooms.size} اتاق", color = Neon, fontSize = 12.sp)
            IconButton(onClick = { refreshRooms() }, enabled = !busy) {
                Text("↻", color = Neon, fontSize = 22.sp)
            }
        }

        if (busy) LinearProgressIndicator(Modifier.fillMaxWidth(), color = Neon, trackColor = White.copy(alpha = 0.10f))
        if (error.isNotBlank()) {
            Text(error, color = Color(0xFFFF8585), fontSize = 12.sp, modifier = Modifier.padding(vertical = 8.dp))
        }
        if (notice.isNotBlank()) {
            Text(notice, color = Gold, fontSize = 12.sp, modifier = Modifier.padding(vertical = 8.dp))
        }

        if (rooms.isEmpty() && error.isBlank()) {
            Card(
                modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
                shape = RoundedCornerShape(20.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFF191225))
            ) {
                Column(Modifier.fillMaxWidth().padding(22.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                    Text("♟", fontSize = 34.sp)
                    Spacer(Modifier.height(8.dp))
                    Text("هنوز اتاق فعالی وجود ندارد", color = White, fontWeight = FontWeight.Bold)
                    Text("اولین اتاق را بساز و دوستانت را دعوت کن.", color = White.copy(alpha = 0.62f), fontSize = 11.sp)
                }
            }
        }

        rooms.forEach { room ->
            val isMember = room.players.contains(session.uid)
            val isHost = room.hostUid == session.uid
            Card(
                modifier = Modifier.fillMaxWidth().padding(vertical = 6.dp),
                shape = RoundedCornerShape(22.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFF191225)),
                border = androidx.compose.foundation.BorderStroke(1.dp, if (isMember) Neon.copy(alpha = 0.55f) else Purple.copy(alpha = 0.35f))
            ) {
                Column(Modifier.fillMaxWidth().padding(16.dp)) {
                    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                        Surface(shape = RoundedCornerShape(14.dp), color = Purple.copy(alpha = 0.20f)) {
                            Text("♟", fontSize = 22.sp, modifier = Modifier.padding(horizontal = 13.dp, vertical = 10.dp), color = Neon)
                        }
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(room.name, color = White, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                            Text("سازنده: ${room.hostNickname}", color = White.copy(alpha = 0.62f), fontSize = 11.sp)
                        }
                        Surface(color = Neon.copy(alpha = 0.12f), shape = RoundedCornerShape(50.dp)) {
                            Text(if (isMember) "عضو هستی" else "عمومی", color = Neon, fontSize = 10.sp,
                                modifier = Modifier.padding(horizontal = 9.dp, vertical = 6.dp))
                        }
                    }
                    Spacer(Modifier.height(13.dp))
                    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                        Text("کد اتاق: ${room.id}", color = Gold, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        Spacer(Modifier.weight(1f))
                        Text("${room.playerCount} / ${room.capacity} بازیکن", color = Neon, fontSize = 11.sp)
                    }
                    Spacer(Modifier.height(8.dp))
                    LinearProgressIndicator(
                        progress = room.playerCount.toFloat() / room.capacity.coerceAtLeast(1).toFloat(),
                        modifier = Modifier.fillMaxWidth().height(5.dp).clip(RoundedCornerShape(10.dp)),
                        color = Neon, trackColor = White.copy(alpha = 0.10f)
                    )
                    Spacer(Modifier.height(12.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (isMember) {
                            OutlinedButton(
                                onClick = { performRoomAction("/rooms/${room.id}?action=leave", successMessage = if (isHost) "اتاق بسته شد." else "از اتاق خارج شدی.") },
                                enabled = !busy,
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(13.dp)
                            ) { Text(if (isHost) "بستن اتاق" else "خروج از اتاق", color = White, fontSize = 12.sp) }
                        } else {
                            Button(
                                onClick = { performRoomAction("/rooms/${room.id}?action=join", successMessage = "با موفقیت وارد اتاق شدی.") },
                                enabled = !busy && settings.allowRoomJoining && room.playerCount < room.capacity,
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(13.dp),
                                colors = ButtonDefaults.buttonColors(containerColor = Purple)
                            ) { Text(when { !settings.allowRoomJoining -> "ورود غیرفعال"; room.playerCount >= room.capacity -> "ظرفیت تکمیل"; else -> "ورود به اتاق" }, color = White, fontSize = 12.sp) }
                        }
                        OutlinedButton(
                            onClick = { selectedRoom = room },
                            modifier = Modifier.weight(1f),
                            shape = RoundedCornerShape(13.dp)
                        ) { Text("جزئیات", color = Neon, fontSize = 12.sp) }
                    }
                }
            }
        }
        Text("فهرست اتاق‌ها هر ۵ ثانیه از سرور به‌روزرسانی می‌شود.", color = White.copy(alpha = 0.45f), fontSize = 10.sp,
            modifier = Modifier.padding(top = 12.dp))
    }

    if (showCreateDialog) {
        AlertDialog(
            onDismissRequest = { if (!busy) showCreateDialog = false },
            containerColor = Color(0xFF21152F),
            title = { Text("ساخت اتاق آنلاین", color = White, fontWeight = FontWeight.Bold) },
            text = {
                Column {
                    OutlinedTextField(
                        value = newRoomName,
                        onValueChange = { newRoomName = it.take(32) },
                        singleLine = true,
                        label = { Text("نام اتاق") },
                        placeholder = { Text("مثلاً شب مافیا") },
                        modifier = Modifier.fillMaxWidth()
                    )
                    Spacer(Modifier.height(12.dp))
                    Text("ظرفیت بازیکنان", color = Neon, fontSize = 12.sp)
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                        listOf(8, 10, 12).forEach { count ->
                            FilterChip(
                                selected = newRoomCapacity == count,
                                onClick = { newRoomCapacity = count },
                                label = { Text(count.toString()) }
                            )
                        }
                    }
                }
            },
            confirmButton = {
                Button(
                    enabled = !busy && newRoomName.trim().isNotBlank(),
                    onClick = {
                        val body = JSONObject().put("name", newRoomName.trim()).put("capacity", newRoomCapacity)
                        showCreateDialog = false
                        performRoomAction("/rooms", body, "اتاق آنلاین ساخته شد.")
                        newRoomName = ""
                        newRoomCapacity = 10
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = Purple)
                ) { Text(if (busy) "در حال ساخت..." else "ساخت اتاق") }
            },
            dismissButton = {
                TextButton(onClick = { showCreateDialog = false }, enabled = !busy) { Text("انصراف", color = White) }
            }
        )
    }

    selectedRoom?.let { room ->
        AlertDialog(
            onDismissRequest = { selectedRoom = null },
            containerColor = Color(0xFF21152F),
            title = { Text(room.name, color = White, fontWeight = FontWeight.Bold) },
            text = {
                Text("کد دعوت اتاق: ${room.id}\nسازنده: ${room.hostNickname}\nبازیکنان: ${room.playerCount} از ${room.capacity}\n\nکد اتاق را برای دوستانت بفرست تا بتوانند آن را در فهرست اتاق‌ها پیدا کنند.",
                    color = White.copy(alpha = 0.78f), lineHeight = 22.sp)
            },
            confirmButton = {
                TextButton(onClick = {
                    val share = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(android.content.Intent.EXTRA_TEXT, "به اتاق ${room.name} در Mafia Online بپیوند. کد اتاق: ${room.id}")
                    }
                    context.startActivity(android.content.Intent.createChooser(share, "دعوت دوستان"))
                }) { Text("دعوت دوستان", color = Neon) }
            },
            dismissButton = {
                TextButton(onClick = { selectedRoom = null }) { Text("بستن", color = White) }
            }
        )
    }
}


@Composable
fun ChatPage() {
    Header("پیام‌ها")
    GameCard("Sara_Gamer", "سلام! خوبی؟")
    GameCard("MafiaBoss", "بریم بازی؟")
    GameCard("KingReza", "آنلاین هستم")
}

@Composable
fun ShopPage() {
    Header("فروشگاه")
    GameCard("🪙 بسته سکه", "خرید سکه برای حساب")
    GameCard("👑 آواتار VIP", "انتخاب آواتار ویژه")
    GameCard("🎁 استیکرها", "مجموعه استیکرهای بازی")
}

@Composable
fun ProfilePage(session: LoginSession, context: android.content.Context, onLogout: () -> Unit) {
    val phone = session.phone
    val prefs = remember(phone) {
        context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
    }
    var firstName by remember(phone) { mutableStateOf(prefs.getString("firstName_$phone", "") ?: "") }
    var lastName by remember(phone) { mutableStateOf(prefs.getString("lastName_$phone", "") ?: "") }
    var nickname by remember(phone) { mutableStateOf(prefs.getString("nickname_$phone", "") ?: "") }
    var birthDate by remember(phone) { mutableStateOf(prefs.getString("birthDate_$phone", "") ?: "") }
    var editProfile by remember { mutableStateOf(false) }
    var savingProfile by remember { mutableStateOf(false) }
    var profileMessage by remember { mutableStateOf("") }
    var photoUri by remember(phone) { mutableStateOf(prefs.getString("photoUri_$phone", null)) }
    var avatarUrl by remember(phone) { mutableStateOf(prefs.getString("avatarUrl_$phone", null)) }
    var cloudAvatar by remember(phone) { mutableStateOf<androidx.compose.ui.graphics.ImageBitmap?>(null) }
    var uploadingPhoto by remember { mutableStateOf(false) }
    var photoError by remember { mutableStateOf("") }
    var galleryPhotos by remember { mutableStateOf<List<GalleryPhoto>>(emptyList()) }
    var galleryBusy by remember { mutableStateOf(false) }
    var galleryStatus by remember { mutableStateOf("") }
    LaunchedEffect(session.uid) {
        galleryPhotos = withContext(Dispatchers.IO) { try { fetchPublicGallery(session) } catch (_: Exception) { emptyList() } }
    }
    val galleryPicker = rememberLauncherForActivityResult(ActivityResultContracts.GetMultipleContents()) { uris ->
        if (uris.isNotEmpty()) {
            galleryBusy = true
            galleryStatus = "در حال بارگذاری عکس‌ها..."
            Thread {
                try {
                    val currentCount = fetchPublicGallery(session).count { it.uid == session.uid }
                    if (currentCount + uris.size > 20) throw IllegalStateException("حداکثر ۲۰ عکس برای هر گالری مجاز است.")
                    uris.forEach { uri -> uploadGalleryPhoto(context, session, uri, java.util.UUID.randomUUID().toString()) }
                    val refreshed = fetchPublicGallery(session)
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        galleryPhotos = refreshed
                        galleryStatus = "عکس‌ها با موفقیت در گالری عمومی ثبت شدند."
                        galleryBusy = false
                    }
                } catch (e: Exception) {
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        galleryStatus = e.message ?: "بارگذاری گالری ناموفق بود."
                        galleryBusy = false
                    }
                }
            }.start()
        }
    }
    val currentAvatarUrl = avatarUrl
    val hasLocalPhoto = !photoUri.isNullOrBlank()
    LaunchedEffect(currentAvatarUrl, hasLocalPhoto) {
        if (!currentAvatarUrl.isNullOrBlank() && !hasLocalPhoto) {
            cloudAvatar = withContext(Dispatchers.IO) {
                try { android.graphics.BitmapFactory.decodeStream(java.net.URL(currentAvatarUrl).openStream())?.asImageBitmap() }
                catch (_: Exception) { null }
            }
        }
    }
    val photoPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri != null) {
            try {
                context.contentResolver.takePersistableUriPermission(
                    uri,
                    android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION
                )
            } catch (_: Exception) { }
            photoUri = uri.toString()
            prefs.edit().putString("photoUri_$phone", photoUri).apply()
            uploadingPhoto = true
            photoError = ""
            Thread {
                try {
                    val uploadedUrl = uploadProfilePhoto(context, session, uri)
                    saveCloudProfile(
                        session,
                        prefs.getString("firstName_$phone", "") ?: "",
                        prefs.getString("lastName_$phone", "") ?: "",
                        prefs.getString("nickname_$phone", "") ?: "",
                        prefs.getString("birthDate_$phone", "") ?: "",
                        prefs.getString("email_$phone", "") ?: "",
                        prefs.getString("inviteCode_$phone", "") ?: "",
                        uploadedUrl,
                        registerInviteCode = false
                    )
                    prefs.edit().putString("avatarUrl_$phone", uploadedUrl).apply()
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        avatarUrl = uploadedUrl
                        cloudAvatar = null
                        uploadingPhoto = false
                    }
                } catch (e: Exception) {
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        uploadingPhoto = false
                        photoError = e.message ?: "بارگذاری عکس ناموفق بود."
                    }
                }
            }.start()
        }
    }

    Header("پروفایل بازیکن")
    Column(
        modifier = Modifier.fillMaxWidth().verticalScroll(rememberScrollState()),
        horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally
    ) {
        val avatar = remember(photoUri) {
            try {
                photoUri?.let { uri ->
                    context.contentResolver.openInputStream(android.net.Uri.parse(uri))?.use {
                        android.graphics.BitmapFactory.decodeStream(it)?.asImageBitmap()
                    }
                }
            } catch (_: Exception) { null }
        }
        val shownAvatar = avatar ?: cloudAvatar
        if (shownAvatar != null) {
            Image(
                bitmap = shownAvatar,
                contentDescription = "تصویر پروفایل",
                modifier = Modifier.size(112.dp),
                contentScale = ContentScale.Crop
            )
        } else {
            Surface(
                modifier = Modifier.size(112.dp),
                shape = RoundedCornerShape(56.dp),
                color = SurfaceDark
            ) {
                Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                    Text("👤", fontSize = 48.sp)
                }
            }
        }
        Spacer(Modifier.height(10.dp))
        Button(
            onClick = { photoPicker.launch(arrayOf("image/*")) },
            enabled = !uploadingPhoto,
            colors = ButtonDefaults.buttonColors(containerColor = Purple)
        ) {
            if (uploadingPhoto) CircularProgressIndicator(modifier = Modifier.size(18.dp), color = White, strokeWidth = 2.dp)
            else Text(if (photoUri == null && avatarUrl.isNullOrBlank()) "انتخاب عکس از گالری" else "تغییر عکس پروفایل")
        }
        if (photoError.isNotBlank()) Text(photoError, color = Color(0xFFFF7777), fontSize = 12.sp)
    }
    Spacer(Modifier.height(18.dp))
    Row(
        modifier = Modifier.fillMaxWidth().padding(top = 8.dp, bottom = 6.dp),
        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
    ) {
        Column(Modifier.weight(1f)) {
            Text("گالری عمومی کاربران", color = Gold, fontSize = 20.sp, fontWeight = FontWeight.Bold)
            Text("عکس‌های این بخش برای سایر کاربران قابل مشاهده است.", color = White.copy(alpha = 0.68f), fontSize = 11.sp)
        }
        Surface(
            modifier = Modifier.size(46.dp).clickable(enabled = !galleryBusy) { galleryPicker.launch("image/*") },
            shape = androidx.compose.foundation.shape.CircleShape,
            color = Purple,
            border = androidx.compose.foundation.BorderStroke(1.dp, Neon),
            shadowElevation = 8.dp
        ) {
            Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                if (galleryBusy) CircularProgressIndicator(modifier = Modifier.size(20.dp), color = White, strokeWidth = 2.dp)
                else Text("+", color = White, fontSize = 32.sp, fontWeight = FontWeight.Light)
            }
        }
    }
    if (galleryStatus.isNotBlank()) Text(galleryStatus, color = Neon, fontSize = 12.sp)
    if (galleryPhotos.isEmpty()) {
        Surface(
            modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
            color = SurfaceDark,
            shape = RoundedCornerShape(18.dp),
            border = androidx.compose.foundation.BorderStroke(1.dp, Purple.copy(alpha = 0.25f))
        ) {
            Text("هنوز عکسی در گالری عمومی ثبت نشده است.", color = White.copy(alpha = 0.6f),
                modifier = Modifier.padding(18.dp), textAlign = TextAlign.Center, fontSize = 12.sp)
        }
    } else {
        galleryPhotos.forEach { GalleryPhotoTile(it) }
    }
    Spacer(Modifier.height(18.dp))
    Text("پروفایل کاربری", color = Gold, fontSize = 22.sp, fontWeight = FontWeight.Bold)
    Surface(
        modifier = Modifier.fillMaxWidth().padding(top = 8.dp),
        shape = RoundedCornerShape(24.dp),
        color = Color(0xFF191225),
        border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.30f))
    ) {
        Column(Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            ProfileInfoRow("نام و نام خانوادگی", "$firstName $lastName".trim().ifBlank { "تکمیل نشده" })
            Divider(color = White.copy(alpha = 0.08f))
            ProfileInfoRow("نام مستعار", nickname.ifBlank { "تکمیل نشده" })
            Divider(color = White.copy(alpha = 0.08f))
            ProfileInfoRow("تاریخ تولد", birthDate.ifBlank { "تکمیل نشده" })
            Divider(color = White.copy(alpha = 0.08f))
            ProfileInfoRow("شماره موبایل", "+$phone")
            Divider(color = White.copy(alpha = 0.08f))
            ProfileInfoRow("شناسه کاربر", session.uid)
            Spacer(Modifier.height(2.dp))
            Button(
                onClick = { editProfile = true },
                modifier = Modifier.fillMaxWidth(),
                colors = ButtonDefaults.buttonColors(containerColor = Purple),
                shape = RoundedCornerShape(14.dp)
            ) { Text("ویرایش مشخصات") }
            if (profileMessage.isNotBlank()) Text(profileMessage, color = Neon, fontSize = 12.sp)
        }
    }
    Spacer(Modifier.height(15.dp))
    val ownInviteCode = prefs.getString("inviteCode_" + phone, "—") ?: "—"
    GameCard("کد دعوت اختصاصی", ownInviteCode)
    Button(
        onClick = {
            val share = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(android.content.Intent.EXTRA_TEXT, "به Mafia Online بپیوند! کد دعوت من: $ownInviteCode")
            }
            context.startActivity(android.content.Intent.createChooser(share, "دعوت دوستان"))
        },
        modifier = Modifier.fillMaxWidth(),
        colors = ButtonDefaults.buttonColors(containerColor = Purple)
    ) { Text("دعوت دوستان و اشتراک‌گذاری کد") }
    val cloudError = prefs.getString("cloudSyncError_" + phone, "") ?: ""
    if (cloudError.isNotBlank()) Text("همگام‌سازی: $cloudError", color = Color(0xFFFF7777), fontSize = 12.sp)
    val referralStatus = prefs.getString("referralStatus_" + phone, "") ?: ""
    if (referralStatus.isNotBlank()) Text(referralStatus, color = Gold, fontSize = 13.sp)
    GameCard("سکه‌ها", prefs.getInt("coins_" + phone, 0).toString() + " سکه")
    GameCard("کد معرف ثبت‌شده", prefs.getString("usedInvite_" + phone, "بدون کد معرف")?.ifBlank { "بدون کد معرف" } ?: "بدون کد معرف")
    GameCard("سطح بازیکن", "سطح ۱")
    GameCard("تنظیمات", "مدیریت حساب کاربری")
    Spacer(Modifier.height(16.dp))
    Button(onClick = onLogout, colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF8B3030))) {
        Text("خروج از حساب")
    }

    if (editProfile) {
        AlertDialog(
            onDismissRequest = { if (!savingProfile) editProfile = false },
            containerColor = Color(0xFF21152F),
            title = { Text("ویرایش اطلاعات کاربری", color = White, fontWeight = FontWeight.Bold) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = firstName, onValueChange = { firstName = it }, label = { Text("نام") }, singleLine = true)
                    OutlinedTextField(value = lastName, onValueChange = { lastName = it }, label = { Text("نام خانوادگی") }, singleLine = true)
                    OutlinedTextField(value = nickname, onValueChange = { nickname = it }, label = { Text("نام مستعار") }, singleLine = true)
                    OutlinedTextField(value = birthDate, onValueChange = { birthDate = it }, label = { Text("تاریخ تولد") }, singleLine = true)
                }
            },
            confirmButton = {
                Button(
                    enabled = !savingProfile && firstName.isNotBlank() && lastName.isNotBlank() && nickname.isNotBlank() && birthDate.isNotBlank(),
                    onClick = {
                        savingProfile = true
                        profileMessage = "در حال ذخیره اطلاعات..."
                        Thread {
                            try {
                                saveCloudProfile(
                                    session, firstName.trim(), lastName.trim(), nickname.trim(), birthDate.trim(),
                                    prefs.getString("email_$phone", "") ?: "",
                                    prefs.getString("inviteCode_$phone", "") ?: "",
                                    avatarUrl ?: "",
                                    registerInviteCode = false
                                )
                                prefs.edit()
                                    .putString("firstName_$phone", firstName.trim())
                                    .putString("lastName_$phone", lastName.trim())
                                    .putString("nickname_$phone", nickname.trim())
                                    .putString("birthDate_$phone", birthDate.trim())
                                    .apply()
                                android.os.Handler(android.os.Looper.getMainLooper()).post {
                                    savingProfile = false
                                    profileMessage = "اطلاعات با موفقیت ذخیره شد."
                                    editProfile = false
                                }
                            } catch (e: Exception) {
                                android.os.Handler(android.os.Looper.getMainLooper()).post {
                                    savingProfile = false
                                    profileMessage = e.message ?: "ذخیره اطلاعات ناموفق بود."
                                }
                            }
                        }.start()
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = Purple)
                ) { Text(if (savingProfile) "در حال ذخیره..." else "ذخیره تغییرات") }
            },
            dismissButton = {
                TextButton(onClick = { editProfile = false }, enabled = !savingProfile) { Text("انصراف", color = White) }
            }
        )
    }
}

@Composable
private fun ProfileInfoRow(label: String, value: String) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        color = Color(0xFF241A32),
        shape = RoundedCornerShape(13.dp),
        border = androidx.compose.foundation.BorderStroke(1.dp, Purple.copy(alpha = 0.16f))
    ) {
        Column(Modifier.fillMaxWidth().padding(horizontal = 13.dp, vertical = 10.dp)) {
            Text(label, color = Neon.copy(alpha = 0.78f), fontSize = 11.sp, fontWeight = FontWeight.Medium)
            Spacer(Modifier.height(4.dp))
            Text(value, color = White, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
        }
    }
}
