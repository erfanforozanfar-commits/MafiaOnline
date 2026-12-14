package com.example.mafiaonline

// Latest profile and navigation polish build

import android.os.Bundle
import android.content.Intent
import android.net.Uri
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.animateContentSize
import androidx.compose.ui.graphics.graphicsLayer
import android.graphics.Color as AndroidColor
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.Canvas
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.horizontalScroll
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
import kotlinx.coroutines.launch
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

private val Background = Color(0xFFF7F5FC)
private val SurfaceDark = Color(0xFFFFFFFF)
private val Purple = Color(0xFF6D28D9)
private val Neon = Color(0xFF8B5CF6)
private val Gold = Color(0xFF6D28D9)
private val White = Color(0xFFFFFFFF)

@Composable
private fun CoinMark(size: androidx.compose.ui.unit.Dp = 24.dp) {
    Box(
        modifier = Modifier
            .size(size)
            .background(
                brush = androidx.compose.ui.graphics.Brush.verticalGradient(
                    listOf(Color(0xFFFFF2B5), Color(0xFFE7B85B), Color(0xFF9A5A16))
                ),
                shape = androidx.compose.foundation.shape.CircleShape
            )
            .border(1.dp, Color(0xFFFFE8A3), androidx.compose.foundation.shape.CircleShape)
            .padding(size * 0.13f)
            .background(
                brush = androidx.compose.ui.graphics.Brush.verticalGradient(
                    listOf(Color(0xFFFFD978), Color(0xFFB87924))
                ),
                shape = androidx.compose.foundation.shape.CircleShape
            )
            .border(1.dp, Color(0xFF8A4F12), androidx.compose.foundation.shape.CircleShape),
        contentAlignment = androidx.compose.ui.Alignment.Center
    ) {
        Text(
            "♠",
            color = Color(0xFF704313),
            fontSize = (size.value * 0.48f).sp,
            fontWeight = FontWeight.Black,
            textAlign = TextAlign.Center
        )
    }
}

data class UiPageSettings(
    val pageTitle: String = "",
    val primary: String = "#7C3AED",
    val accent: String = "#A78BFA",
    val background: String = "#F7F5FC",
    val cardColor: String = "#FFFFFF",
    val cardRadius: Int = 18,
    val buttonStyle: String = "gradient",
    val textScale: Float = 1f,
    val backgroundImage: String = ""
) {
    fun backgroundColor(): Color = try { Color(AndroidColor.parseColor(background)) } catch (_: Exception) { Background }
    fun primaryColor(): Color = try { Color(AndroidColor.parseColor(primary)) } catch (_: Exception) { Purple }
    fun accentColor(): Color = try { Color(AndroidColor.parseColor(accent)) } catch (_: Exception) { Gold }
    fun cardColorValue(): Color = try { Color(AndroidColor.parseColor(cardColor)) } catch (_: Exception) { SurfaceDark }
}

data class NavUiSettings(
    val background: String = "#FFFFFF", val active: String = "#EEE7FF",
    val activeIcon: String = "#6D28D9", val inactiveIcon: String = "#8B8497",
    val activeText: String = "#5B21B6", val inactiveText: String = "#777180",
    val height: Int = 82, val barRadius: Int = 28, val buttonRadius: Int = 12,
    val iconSize: Int = 24, val labelSize: Int = 9,
    val showLabels: Boolean = true, val indicator: Boolean = true
) {
    fun color(value: String, fallback: Color): Color = try { Color(AndroidColor.parseColor(value)) } catch (_: Exception) { fallback }
}

data class AppSettings(
    val appName: String = "Mafia Online",
    val primaryColor: String = "#7C3AED",
    val announcement: String = "به دنیای مافیا خوش آمدی!",
    val showShop: Boolean = true,
    val showChat: Boolean = true,
    val bannerUrl: String = "",
    val randomGameBannerUrl: String = "",
    val friendlyGameBannerUrl: String = "",
    val gameHistoryBannerUrl: String = "",
    val watchGameBannerUrl: String = "",
    val navHomeLabel: String = "خانه", val navHomeIcon: String = "⌂",
    val navGameLabel: String = "بازی", val navGameIcon: String = "♟",
    val navChatLabel: String = "چت", val navChatIcon: String = "◉",
    val navShopLabel: String = "فروشگاه", val navShopIcon: String = "◇",
    val navOrder: String = "home,game,chat,shop",
    val appEnabled: Boolean = true,
    val maintenanceMessage: String = "برنامه موقتاً غیرفعال است. لطفاً بعداً دوباره تلاش کنید.",
    val roomsEnabled: Boolean = true,
    val allowRoomCreation: Boolean = true,
    val allowRoomJoining: Boolean = true,
    val pageUi: Map<String, UiPageSettings> = emptyMap(),
    val navUi: NavUiSettings = NavUiSettings(),
    val homeLayout: HomeLayoutSettings = HomeLayoutSettings()
)
data class HomeLayoutSettings(
    val showHeaderProfile: Boolean = true,
    val showProfile: Boolean = false,
    val profilePosition: String = "top",
    val showTopRules: Boolean = false,
    val showRulesTile: Boolean = true,
    val showRoomEntry: Boolean = true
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
        val pageUiFields = fields.optJSONObject("pageUi")?.optJSONObject("mapValue")?.optJSONObject("fields")
        val pageUi = mutableMapOf<String, UiPageSettings>()
        pageUiFields?.keys()?.forEach { pageKey ->
            val values = pageUiFields.optJSONObject(pageKey)?.optJSONObject("mapValue")?.optJSONObject("fields") ?: return@forEach
            fun uiString(key: String, fallback: String) = readString(values, key, fallback)
            pageUi[pageKey] = UiPageSettings(
                pageTitle = uiString("pageTitle", ""),
                primary = uiString("primary", "#843BE8"),
                accent = uiString("accent", "#E7B85B"),
                background = uiString("background", "#09070D"),
                cardColor = uiString("cardColor", "#191225"),
                cardRadius = uiString("cardRadius", "18").toIntOrNull()?.coerceIn(8, 36) ?: 18,
                buttonStyle = uiString("buttonStyle", "gradient"),
                textScale = uiString("textScale", "1").toFloatOrNull()?.coerceIn(0.8f, 1.3f) ?: 1f,
                backgroundImage = uiString("backgroundImage", "")
            )
        }
        val homeFields = fields.optJSONObject("homeLayout")?.optJSONObject("mapValue")?.optJSONObject("fields") ?: JSONObject()
        val homeLayout = HomeLayoutSettings(
            showHeaderProfile = readBoolean(homeFields, "showHeaderProfile", true),
            showProfile = readBoolean(homeFields, "showProfile", false),
            profilePosition = readString(homeFields, "profilePosition", "top"),
            showTopRules = readBoolean(homeFields, "showTopRules", false),
            showRulesTile = readBoolean(homeFields, "showRulesTile", true),
            showRoomEntry = readBoolean(homeFields, "showRoomEntry", true)
        )
        val navFields = fields.optJSONObject("navUi")?.optJSONObject("mapValue")?.optJSONObject("fields") ?: JSONObject()
        fun navString(key: String, fallback: String) = readString(navFields, key, fallback)
        val navUi = NavUiSettings(
            background = navString("background", "#FFFFFF"), active = navString("active", "#EEE7FF"),
            activeIcon = navString("activeIcon", "#6D28D9"), inactiveIcon = navString("inactiveIcon", "#8B8497"),
            activeText = navString("activeText", "#5B21B6"), inactiveText = navString("inactiveText", "#777180"),
            height = navString("height", "82").toIntOrNull()?.coerceIn(60, 110) ?: 82,
            barRadius = navString("barRadius", "28").toIntOrNull()?.coerceIn(8, 40) ?: 28,
            buttonRadius = navString("buttonRadius", "12").toIntOrNull()?.coerceIn(4, 30) ?: 12,
            iconSize = navString("iconSize", "24").toIntOrNull()?.coerceIn(16, 32) ?: 24,
            labelSize = navString("labelSize", "9").toIntOrNull()?.coerceIn(7, 14) ?: 9,
            showLabels = readBoolean(navFields, "showLabels", true), indicator = readBoolean(navFields, "indicator", true)
        )
        AppSettings(
            appName = readString(fields, "appName", "Mafia Online"),
            primaryColor = readString(fields, "primaryColor", "#7C3AED"),
            announcement = readString(fields, "announcement", "به دنیای مافیا خوش آمدی!"),
            showShop = readBoolean(fields, "showShop", true),
            showChat = readBoolean(fields, "showChat", true),
            bannerUrl = readString(fields, "bannerUrl", ""),
            randomGameBannerUrl = readString(fields, "randomGameBannerUrl", ""),
            friendlyGameBannerUrl = readString(fields, "friendlyGameBannerUrl", ""),
            gameHistoryBannerUrl = readString(fields, "gameHistoryBannerUrl", ""),
            watchGameBannerUrl = readString(fields, "watchGameBannerUrl", ""),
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
            allowRoomJoining = readBoolean(fields, "allowRoomJoining", true),
            pageUi = pageUi,
            navUi = navUi,
            homeLayout = homeLayout
        )
    } finally {
        connection.disconnect()
    }
}

private const val FIREBASE_API_KEY = "AIzaSyDWG4MSoXBuyXLXA0nSA8jVjOEncdmkBJ0"
private const val REPORTS_ANNOUNCEMENTS_API = "https://mafia-online-ai.erfanforozanfar.workers.dev"

private data class PublicAnnouncement(val id: String, val title: String, val message: String, val type: String)

private fun fetchPublicAnnouncements(): List<PublicAnnouncement> {
    val connection = (URL(REPORTS_ANNOUNCEMENTS_API + "/announcements").openConnection() as HttpURLConnection).apply {
        connectTimeout = 15000; readTimeout = 15000
    }
    return try {
        val text = connection.inputStream.bufferedReader().use { it.readText() }
        val array = JSONObject(text).optJSONArray("announcements") ?: org.json.JSONArray()
        (0 until array.length()).mapNotNull { index ->
            val item = array.optJSONObject(index) ?: return@mapNotNull null
            PublicAnnouncement(item.optString("id"), item.optString("title"), item.optString("message"), item.optString("type"))
        }
    } finally { connection.disconnect() }
}

private fun submitViolationReport(session: LoginSession, targetUid: String, category: String, details: String, context: String) {
    val connection = (URL(REPORTS_ANNOUNCEMENTS_API + "/reports").openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"; connectTimeout = 15000; readTimeout = 15000; doOutput = true
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
        setRequestProperty("Content-Type", "application/json")
    }
    try {
        val body = JSONObject().put("targetUid", targetUid).put("category", category).put("details", details).put("context", context)
        connection.outputStream.bufferedWriter().use { it.write(body.toString()) }
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream?.bufferedReader()?.use { it.readText() } ?: "{}"
        if (connection.responseCode !in 200..299) throw IllegalStateException(JSONObject(text).optString("error", "ثبت گزارش ناموفق بود."))
    } finally { connection.disconnect() }
}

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
                    code.contains("EMAIL_EXISTS") -> "این ایمیل قبلاً ثبت شده است؛ با حساب قبلی وارد شوید."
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

private fun createOrLogin(phone: String, password: String, create: Boolean, realEmail: String = ""): LoginSession {
    val normalized = normalizeIranPhone(phone) ?: throw IllegalArgumentException("شماره موبایل ایران را به‌صورت 09xxxxxxxxx وارد کنید.")
    if (password.length < 6) throw IllegalArgumentException("رمز عبور باید حداقل ۶ کاراکتر باشد.")
    val emailForAuth = if (realEmail.isNotBlank()) realEmail.trim().lowercase() else phoneLoginEmail(normalized)
    if ((create || realEmail.isNotBlank()) && !android.util.Patterns.EMAIL_ADDRESS.matcher(emailForAuth).matches()) {
        throw IllegalArgumentException("ایمیل معتبر وارد کنید.")
    }
    val action = if (create) "signUp" else "signInWithPassword"
    val body = JSONObject()
        .put("email", emailForAuth)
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

private fun usernameForUid(uid: String): String = "mafia_" + uid.lowercase()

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
        .put("username", firestoreString(usernameForUid(session.uid)))
    firestoreCall("PATCH", "users/${session.uid}", session.idToken, JSONObject().put("fields", fields))
    val publicFields = JSONObject().put("nickname", firestoreString(nickname)).put("avatarUrl", firestoreString(avatarUrl)).put("username", firestoreString(usernameForUid(session.uid)))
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
    val stableUsername = value("username").ifBlank { usernameForUid(session.uid) }
    if (value("username").isBlank()) {
        firestoreCall("PATCH", "users/${session.uid}", session.idToken, JSONObject().put("fields", JSONObject().put("username", firestoreString(stableUsername))))
    }
    val publicFields = JSONObject()
        .put("nickname", firestoreString(value("nickname")))
        .put("avatarUrl", firestoreString(value("avatarUrl")))
        .put("username", firestoreString(stableUsername))
        .put("bio", firestoreString(value("bio")))
        .put("favoriteRole", firestoreString(value("favoriteRole").ifBlank { "فرقی ندارد" }))
    firestoreCall("PATCH", "publicProfiles/${session.uid}", session.idToken, JSONObject().put("fields", publicFields))
    val prefs = context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
    prefs.edit()
        .putString("firstName_" + session.phone, value("firstName"))
        .putString("lastName_" + session.phone, value("lastName"))
        .putString("nickname_" + session.phone, value("nickname"))
        .putString("bio_" + session.phone, value("bio"))
        .putString("favoriteRole_" + session.phone, value("favoriteRole").ifBlank { "فرقی ندارد" })
        .putString("birthDate_" + session.phone, value("birthDate"))
        .putString("email_" + session.phone, value("email"))
        .putString("inviteCode_" + session.phone, value("inviteCode"))
        .putString("avatarUrl_" + session.phone, value("avatarUrl"))
        .putString("username_" + session.phone, stableUsername)
        .putString("memberSince_" + session.phone, doc.optString("createTime", ""))
        .putString("accountStatus_" + session.phone, value("accountStatus").ifBlank { value("status").ifBlank { "فعال" } })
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
    val connection = (URL("https://mafia-online-ai.erfanforozanfar.workers.dev/gallery/public").openConnection() as HttpURLConnection).apply {
        requestMethod = "GET"
        connectTimeout = 20000
        readTimeout = 20000
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
    }
    return try {
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream.bufferedReader().use { it.readText() }
        if (connection.responseCode !in 200..299) throw IllegalStateException("دریافت گالری عمومی ناموفق بود: $text")
        val rows = JSONObject(text).optJSONArray("photos") ?: org.json.JSONArray()
        (0 until rows.length()).mapNotNull { index ->
            val item = rows.optJSONObject(index) ?: return@mapNotNull null
            val uid = item.optString("uid")
            val url = item.optString("url")
            val id = item.optString("id")
            if (uid.isBlank() || url.isBlank()) null else GalleryPhoto(id, uid, url)
        }
    } finally { connection.disconnect() }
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


private const val LATEST_RELEASE_API = "https://api.github.com/repos/erfanforozanfar-commits/MafiaOnline/releases/latest"
private const val LATEST_APK_DOWNLOAD = "https://github.com/erfanforozanfar-commits/MafiaOnline/releases/latest/download/MafiaOnline.apk"

private fun fetchLatestAppVersion(): String? {
    val connection = (URL(LATEST_RELEASE_API).openConnection() as HttpURLConnection).apply {
        requestMethod = "GET"
        connectTimeout = 10000
        readTimeout = 10000
        setRequestProperty("Accept", "application/vnd.github+json")
        setRequestProperty("X-GitHub-Api-Version", "2022-11-28")
    }
    return try {
        if (connection.responseCode !in 200..299) return null
        JSONObject(connection.inputStream.bufferedReader().use { it.readText() })
            .optString("tag_name")
            .removePrefix("v")
            .takeIf { it.isNotBlank() }
    } finally { connection.disconnect() }
}

private fun isNewerVersion(latest: String, current: String): Boolean {
    val a = latest.split('.').map { it.toIntOrNull() ?: 0 }
    val b = current.split('.').map { it.toIntOrNull() ?: 0 }
    for (i in 0 until maxOf(a.size, b.size)) {
        val left = a.getOrElse(i) { 0 }
        val right = b.getOrElse(i) { 0 }
        if (left != right) return left > right
    }
    return false
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme(
                colorScheme = lightColorScheme(
                    primary = Color(0xFF7C3AED),
                    onPrimary = Color.White,
                    secondary = Color(0xFF8B5CF6),
                    onSecondary = Color.White,
                    background = Color(0xFFF7F5FC),
                    onBackground = Color(0xFF302442),
                    surface = Color.White,
                    onSurface = Color(0xFF302442),
                    surfaceVariant = Color(0xFFEDE5FC),
                    onSurfaceVariant = Color(0xFF625873),
                    outline = Color(0xFFD9CCF2)
                )
            ) {
                MafiaApp()
            }
        }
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
    var updateAvailable by remember { mutableStateOf<String?>(null) }
    var homeAvatar by remember { mutableStateOf<androidx.compose.ui.graphics.ImageBitmap?>(null) }
    val performanceProfile = rememberMafiaPerformanceProfile()
    var selectedVoiceRoom by remember { mutableStateOf<OnlineRoom?>(null) }

    LaunchedEffect(session?.uid, page) {
        val activeSession = session
        if (page == "خانه" && activeSession != null) {
            homeAvatar = withContext(Dispatchers.IO) {
                val prefs = context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
                val localUri = prefs.getString("photoUri_${activeSession.phone}", "") ?: ""
                val remoteUrl = prefs.getString("avatarUrl_${activeSession.phone}", "") ?: ""
                try {
                    val localBitmap = if (localUri.isNotBlank()) {
                        context.contentResolver.openInputStream(Uri.parse(localUri))?.use {
                            android.graphics.BitmapFactory.decodeStream(it)?.asImageBitmap()
                        }
                    } else null
                    localBitmap ?: if (remoteUrl.isNotBlank()) {
                        (URL(remoteUrl).openConnection() as HttpURLConnection).run {
                            connectTimeout = 10000
                            readTimeout = 10000
                            inputStream.use { android.graphics.BitmapFactory.decodeStream(it)?.asImageBitmap() }
                        }
                    } else null
                } catch (_: Exception) { null }
            }
        }
    }

    LaunchedEffect(Unit) {
        Thread {
            val latest = try { fetchLatestAppVersion() } catch (_: Exception) { null }
            val installed = try {
                @Suppress("DEPRECATION")
                context.packageManager.getPackageInfo(context.packageName, 0).versionName ?: "0"
            } catch (_: Exception) { "0" }
            if (latest != null && isNewerVersion(latest, installed)) {
                android.os.Handler(android.os.Looper.getMainLooper()).post { updateAvailable = latest }
            }
        }.start()
    }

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


    updateAvailable?.let { latest ->
        AlertDialog(
            onDismissRequest = { updateAvailable = null },
            title = { Text("نسخه جدید Mafia Online آماده است") },
            text = { Text("نسخه $latest منتشر شده است. برای دریافت آخرین نسخه، دانلود را انتخاب کنید.") },
            confirmButton = {
                TextButton(onClick = {
                    updateAvailable = null
                    context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(LATEST_APK_DOWNLOAD)))
                }) { Text("دانلود و به‌روزرسانی") }
            },
            dismissButton = {
                TextButton(onClick = { updateAvailable = null }) { Text("بعداً") }
            }
        )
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

    // Android system back navigates through the app instead of closing it from inner pages.
    BackHandler(enabled = page != "خانه") {
        page = when (page) {
            "تنظیمات" -> "پروفایل"
            "پروفایل" -> "خانه"
            "اتاق صوتی" -> "بازی"
            "انتخاب بازی", "اعلان‌ها", "قوانین", "سناریوها", "آموزش" -> "خانه"
            else -> "خانه"
        }
    }

    // نوار اصلی چهار مقصد دارد؛ ترتیب آن از تنظیمات مدیریتی خوانده می‌شود.
    // تنظیمات شخصی همچنان از صفحه پروفایل در دسترس است.
    val navDefinitions = mapOf(
        "home" to Triple("خانه", settings.navHomeLabel, settings.navHomeIcon),
        "game" to Triple("بازی", settings.navGameLabel, settings.navGameIcon),
        "chat" to Triple("چت", "پیام‌رسان", settings.navChatIcon),
        "shop" to Triple("فروشگاه", settings.navShopLabel, settings.navShopIcon)
    )
    val configuredOrder = settings.navOrder.split(",")
        .map { it.trim() }
        .filter { it in navDefinitions }
        .distinct()
    val navigationItems = (configuredOrder + listOf("home", "game", "chat", "shop"))
        .distinct()
        .filter { key -> key != "chat" || settings.showChat }
        .filter { key -> key != "shop" || settings.showShop }
        .mapNotNull { navDefinitions[it] }

    if (page == "چت" && !settings.showChat) page = "خانه"
    if (page == "فروشگاه" && !settings.showShop) page = "خانه"

    val activePageKey = when (page) {
        "پروفایل" -> "profile"
        "فروشگاه" -> "shop"
        "چت" -> "chat"
        "بازی", "اتاق صوتی" -> "rooms"
        else -> "home"
    }
    val activePageUi = settings.pageUi[activePageKey] ?: UiPageSettings()
    val navUi = settings.navUi
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Box(modifier = Modifier.fillMaxSize()) {
            CinematicBackground(profile = performanceProfile)
            Scaffold(
            modifier = Modifier.fillMaxSize(),
            containerColor = Color.Transparent,
            bottomBar = {
                if (page != "پروفایل" && page != "تنظیمات") {
                    Surface(
                    modifier = Modifier.fillMaxWidth()
                        .navigationBarsPadding()
                        .padding(horizontal = 12.dp, vertical = 8.dp)
                        .border(1.dp, navUi.color(navUi.active, Color(0xFF654487)).copy(alpha = 0.72f), RoundedCornerShape(navUi.barRadius.dp)),
                    color = navUi.color(navUi.background, Color(0xFFFFFFFF)),
                    shape = RoundedCornerShape(navUi.barRadius.dp),
                    shadowElevation = 22.dp
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth()
                            .height(navUi.height.dp)
                            .padding(horizontal = 7.dp, vertical = 7.dp),
                        horizontalArrangement = Arrangement.spacedBy(4.dp),
                        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                    ) {
                        navigationItems.forEach { item ->
                            val (route, label, icon) = item
                            val selected = page == route
                            val tileColor by androidx.compose.animation.animateColorAsState(
                                targetValue = if (selected) navUi.color(navUi.active, activePageUi.primaryColor()).copy(alpha = 0.30f) else Color.Transparent,
                                label = "nav-tile"
                            )
                            val iconColor by androidx.compose.animation.animateColorAsState(
                                targetValue = if (selected) navUi.color(navUi.activeIcon, activePageUi.accentColor()) else navUi.color(navUi.inactiveIcon, Color(0xFF8B8497)),
                                label = "nav-icon"
                            )
                            val labelColor by androidx.compose.animation.animateColorAsState(
                                targetValue = if (selected) navUi.color(navUi.activeText, White) else navUi.color(navUi.inactiveText, Color(0xFF6B6475)),
                                label = "nav-label"
                            )
                            Column(
                                modifier = Modifier.weight(1f).fillMaxHeight()
                                    .clip(RoundedCornerShape(navUi.buttonRadius.dp))
                                    .background(tileColor)
                                    .clickable { page = route }
                                    .animateContentSize()
                                    .padding(horizontal = 2.dp, vertical = 4.dp),
                                horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.Center
                            ) {
                                Box(
                                    modifier = Modifier.size(if (selected) 36.dp else 31.dp)
                                        .clip(RoundedCornerShape(if (selected) 13.dp else 11.dp))
                                        .background(
                                            if (selected) androidx.compose.ui.graphics.Brush.verticalGradient(
                                                listOf(navUi.color(navUi.active, Color(0xFFF1EAFF)), navUi.color(navUi.active, Color(0xFFE7DCFF)))
                                            ) else androidx.compose.ui.graphics.Brush.verticalGradient(
                                                listOf(Color.Transparent, Color.Transparent)
                                            )
                                        )
                                        .then(
                                            if (selected) Modifier.border(
                                                1.dp, Color(0xFFD8B5FF).copy(alpha = 0.55f),
                                                RoundedCornerShape(13.dp)
                                            ) else Modifier
                                        ),
                                    contentAlignment = androidx.compose.ui.Alignment.Center
                                ) {
                                    if (route == "خانه") {
                                        PremiumHomeIcon(color = iconColor)
                                    } else {
                                        Text(
                                            icon,
                                            color = iconColor,
                                            fontSize = (navUi.iconSize + if (selected) 1 else 0).sp,
                                            fontWeight = FontWeight.ExtraBold
                                        )
                                    }
                                }
                                if (navUi.showLabels) {
                                    Spacer(Modifier.height(3.dp))
                                    Text(
                                        label,
                                        color = labelColor,
                                        fontSize = (navUi.labelSize + if (selected) 1 else 0).sp,
                                        fontWeight = if (selected) FontWeight.ExtraBold else FontWeight.Medium,
                                        maxLines = 1
                                    )
                                }
                                if (navUi.indicator) {
                                    Spacer(Modifier.height(4.dp))
                                    Box(
                                        Modifier.width(if (selected) 22.dp else 4.dp)
                                            .height(3.dp)
                                            .clip(RoundedCornerShape(4.dp))
                                            .background(
                                                if (selected) navUi.color(navUi.activeIcon, activePageUi.accentColor()) else Color.Transparent
                                            )
                                    )
                                }
                            }
                        }
                    }
                    }
                }
            }
        ) { padding ->
            Column(
                modifier = Modifier.fillMaxSize().background(Color.Transparent).padding(padding)
                    .then(if (page == "پروفایل" || page == "تنظیمات") Modifier else Modifier.padding(horizontal = 16.dp, vertical = 8.dp))
            ) {
                if (page == "خانه") {
                    Column(modifier = Modifier.fillMaxWidth().padding(bottom = 7.dp)) {
                        Box(modifier = Modifier.fillMaxWidth().height(34.dp)) {
                            Text(
                                "MAFIA ONLINE",
                                modifier = Modifier.align(androidx.compose.ui.Alignment.Center),
                                color = LobbyTeal,
                                fontSize = 19.sp,
                                fontWeight = FontWeight.Black,
                                letterSpacing = 1.4.sp
                            )
                        }
                        if (settings.homeLayout.showHeaderProfile) CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Ltr) {
                            Row(
                                modifier = Modifier.fillMaxWidth().height(48.dp),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                            ) {
                                Surface(
                                    modifier = Modifier.size(50.dp).offset(y = (-22).dp).clickable { page = "پروفایل" },
                                    shape = androidx.compose.foundation.shape.CircleShape,
                                    color = LobbyPanel,
                                    border = androidx.compose.foundation.BorderStroke(1.5.dp, LobbyTeal.copy(alpha = 0.9f)),
                                    shadowElevation = 8.dp
                                ) {
                                    Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                                        if (homeAvatar != null) {
                                            Image(
                                                bitmap = homeAvatar!!,
                                                contentDescription = "عکس پروفایل",
                                                modifier = Modifier.fillMaxSize().clip(androidx.compose.foundation.shape.CircleShape),
                                                contentScale = ContentScale.Crop
                                            )
                                        } else {
                                            Text("👤", fontSize = 22.sp)
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else if (page == "چت") {
                    Row(
                        modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                    ) {
                        Text(activePageUi.pageTitle.ifBlank { "MAFIA ONLINE" }, color = activePageUi.accentColor().copy(alpha = 0.9f),
                            fontSize = (11f * activePageUi.textScale).sp, fontWeight = FontWeight.Bold)
                        Surface(
                            modifier = Modifier.size(46.dp).offset(y = (-5).dp).clickable { page = "پروفایل" },
                            shape = androidx.compose.foundation.shape.CircleShape,
                            color = Color(0xAA8B45C5),
                            border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.8f)),
                            shadowElevation = 10.dp
                        ) {
                            Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                                if (homeAvatar != null) {
                                    Image(bitmap = homeAvatar!!, contentDescription = "عکس پروفایل",
                                        modifier = Modifier.fillMaxSize().clip(androidx.compose.foundation.shape.CircleShape),
                                        contentScale = ContentScale.Crop)
                                } else Text("👤", fontSize = 23.sp)
                            }
                        }
                    }
                } else if (page != "پروفایل" && page != "تنظیمات") {
                    Text(activePageUi.pageTitle.ifBlank { "MAFIA ONLINE" }, color = activePageUi.accentColor().copy(alpha = 0.9f),
                        fontSize = (11f * activePageUi.textScale).sp, fontWeight = FontWeight.Bold,
                        modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp))
                }
                MafiaPageTransition(page, modifier = Modifier.weight(1f).fillMaxWidth()) { targetPage ->
                    when (targetPage) {
                    "خانه" -> HomePage(settings, session!!, performanceProfile) { page = it }
                    "اعلان‌ها" -> AnnouncementsPage(session!!)
                    "قوانین" -> RulesPage()
                    "سناریوها" -> ScenariosPage()
                    "آموزش" -> TutorialPage()
                    "انتخاب بازی" -> GameHubPage(settings, onBack = { page = "خانه" }, onNavigate = { page = it })
                    "بازی" -> RoomsPage(session!!, context, settings) { room ->
                        selectedVoiceRoom = room
                        page = "اتاق صوتی"
                    }
                    "اتاق صوتی" -> selectedVoiceRoom?.let { room ->
                        VoiceRoomPage(room, session = session!!, isHost = room.hostUid == session!!.uid) {
                            selectedVoiceRoom = null
                            page = "بازی"
                        }
                    }
                    "چت" -> ChatPage(session!!)
                    "فروشگاه" -> ShopPage(session!!, context)
                    "پروفایل" -> ProfilePage(session!!, context, onSettings = { page = "تنظیمات" }) {
                        clearSession(context)
                        session = null
                    }
                    "تنظیمات" -> UserSettingsPage(session!!, onBack = { page = "پروفایل" }, onLogout = {
                        clearSession(context)
                        session = null
                    })
                    }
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
            Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = Color(0xFFFFFFFF)),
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
    var email by remember { mutableStateOf("") }
    var referralCode by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var confirmPassword by remember { mutableStateOf("") }
    var createAccount by remember { mutableStateOf(true) }
    var rulesOpened by remember { mutableStateOf(false) }
    var rulesAccepted by remember { mutableStateOf(false) }
    var showRulesDialog by remember { mutableStateOf(false) }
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

    if (showRulesDialog) {
        AlertDialog(
            onDismissRequest = { showRulesDialog = false },
            containerColor = Color(0xFFFFFFFF),
            title = { Text("قوانین و مقررات Mafia Online", color = Gold, fontWeight = FontWeight.Bold) },
            text = {
                Box(Modifier.fillMaxWidth().heightIn(max = 440.dp)) {
                    RulesPage()
                }
            },
            confirmButton = {
                TextButton(onClick = {
                    rulesOpened = true
                    showRulesDialog = false
                }) {
                    Text("مطالعه کردم", color = Neon, fontWeight = FontWeight.Bold)
                }
            },
            dismissButton = {
                TextButton(onClick = { showRulesDialog = false }) {
                    Text("بستن", color = White.copy(alpha = 0.75f))
                }
            }
        )
    }

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Box(
            Modifier.fillMaxSize()
                .background(
                    androidx.compose.ui.graphics.Brush.verticalGradient(
                        listOf(Color(0xFFF7F5FC), Color(0xFF160824), Color(0xFFF7F5FC))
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
                Text("MAFIA", color = Color(0xFF302442), fontSize = 42.sp,
                    fontWeight = FontWeight.Black, letterSpacing = 4.sp)
                Text("ONLINE", color = Color(0xFFC16BFF), fontSize = 24.sp,
                    fontWeight = FontWeight.ExtraBold, letterSpacing = 6.sp)
                Text("به دنیای مافیا خوش آمدید", color = Color(0xFF302442),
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
                                .background(Color(0xFFF7F5FC), RoundedCornerShape(18.dp))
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
                                            color = if (active) Color.White else Color(0xFF302442),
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
                                color = Color(0xFFF0EAFE),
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

                        AuthGlassField(email, { email = it.trim(); error = "" }, if (createAccount) "ایمیل واقعی" else "ایمیل حساب (برای حساب‌های جدید)", false)
                        Spacer(Modifier.height(10.dp))
                        AuthGlassField(phone, { phone = it; error = "" }, "شماره موبایل", false, true)
                        Spacer(Modifier.height(10.dp))
                        AuthGlassField(password, { password = it; error = "" }, "رمز عبور", true)
                        if (createAccount) {
                            Spacer(Modifier.height(10.dp))
                            AuthGlassField(confirmPassword, { confirmPassword = it; error = "" }, "تکرار رمز عبور", true)
                            Card(
                                modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                                shape = RoundedCornerShape(14.dp),
                                colors = CardDefaults.cardColors(containerColor = Color(0xFFF0EAFE)),
                                border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF76509A))
                            ) {
                                Column(Modifier.fillMaxWidth().padding(12.dp)) {
                                    TextButton(
                                        onClick = { showRulesDialog = true },
                                        modifier = Modifier.align(androidx.compose.ui.Alignment.End)
                                    ) {
                                        Text(if (rulesOpened) "📜 مشاهده دوباره قوانین و مقررات" else "📜 مطالعه قوانین و مقررات",
                                            color = Gold, fontWeight = FontWeight.Bold)
                                    }
                                    Row(
                                        modifier = Modifier.fillMaxWidth(),
                                        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                                    ) {
                                        androidx.compose.material3.Checkbox(
                                            checked = rulesAccepted,
                                            enabled = rulesOpened,
                                            onCheckedChange = { rulesAccepted = it },
                                            colors = androidx.compose.material3.CheckboxDefaults.colors(
                                                checkedColor = Color(0xFF9B35F1),
                                                uncheckedColor = Color(0xFFBDA9CE),
                                                checkmarkColor = Color.White,
                                                disabledUncheckedColor = Color(0xFF675875)
                                            )
                                        )
                                        Text(
                                            "قوانین و مقررات را مطالعه کردم و می‌پذیرم.",
                                            color = if (rulesOpened) Color(0xFFCAB6D9) else Color(0xFF8F819B),
                                            fontSize = 11.sp,
                                            modifier = Modifier.weight(1f)
                                        )
                                    }
                                    if (!rulesOpened) Text(
                                        "ابتدا قوانین را باز کنید؛ سپس امکان تأیید فعال می‌شود.",
                                        color = Color(0xFFE7B66B), fontSize = 10.sp,
                                        modifier = Modifier.fillMaxWidth().padding(top = 3.dp),
                                        textAlign = TextAlign.End
                                    )
                                }
                            }
                        }

                        if (error.isNotBlank()) {
                            Text(error, color = Color(0xFFFF9DAF), fontSize = 12.sp,
                                modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
                                textAlign = TextAlign.Center)
                        }

                        MafiaAnimatedButton(
                            onClick = {
                                if (busy) return@MafiaAnimatedButton
                                when {
                                    createAccount && !rulesOpened -> error = "ابتدا قوانین و مقررات را مطالعه کنید."
                                    createAccount && !rulesAccepted -> error = "برای ساخت حساب، تأیید قوانین و مقررات الزامی است."
                                    phone.isBlank() -> error = "شماره موبایل را وارد کنید."
                                    password.length < 6 -> error = "رمز عبور باید حداقل ۶ کاراکتر باشد."
                                    createAccount && firstName.isBlank() -> error = "نام را وارد کنید."
                                    createAccount && lastName.isBlank() -> error = "نام خانوادگی را وارد کنید."
                                    createAccount && nickname.isBlank() -> error = "نام مستعار را وارد کنید."
                                    createAccount && birthDate.isBlank() -> error = "تاریخ تولد را وارد کنید."
                                    createAccount && email.isBlank() -> error = "ایمیل را وارد کنید."
                                    (createAccount || email.isNotBlank()) && !android.util.Patterns.EMAIL_ADDRESS.matcher(email.trim()).matches() -> error = "ایمیل معتبر وارد کنید."
                                    createAccount && password != confirmPassword -> error = "تکرار رمز عبور یکسان نیست."
                                    else -> {
                                        busy = true
                                        error = ""
                                        Thread {
                                            try {
                                                val result = createOrLogin(phone, password, createAccount, email)
                                                if (createAccount) {
                                                    val generatedCode = "MF" + java.util.UUID.randomUUID()
                                                        .toString().replace("-", "").take(8).uppercase()
                                                    val profileEmail = email.trim()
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
        textStyle = TextStyle(color = Color(0xFF302442), textAlign = TextAlign.Right, fontSize = 14.sp),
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
            focusedTextColor = Color(0xFF302442), unfocusedTextColor = Color(0xFF302442),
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
        colors = CardDefaults.cardColors(containerColor = Color(0xFFFFFFFF)),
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
private fun RulesPage() {
    val sections = listOf(
        "هدف بازی" to "بازیکنان در دو گروه اصلی شهروندان و مافیا بازی می‌کنند. هر گروه با همکاری و تصمیم‌گیری درست تلاش می‌کند گروه مقابل را از بازی خارج کند.",
        "چرخه شب و روز" to "بازی با اعلام گرداننده بین شب و روز جابه‌جا می‌شود. در شب، نقش‌های دارای توانایی طبق ترتیب اعلام‌شده اقدام می‌کنند؛ در روز، بازیکنان درباره اتفاقات گفت‌وگو می‌کنند.",
        "مرحله شب" to "بازیکنان باید سکوت کنند و فقط نقش‌هایی که نوبت اقدام دارند، انتخاب خود را به گرداننده اعلام کنند. افشای پیام‌ها یا اطلاعات خصوصی شب مجاز نیست.",
        "گفت‌وگو و رأی‌گیری روز" to "در روز، هر بازیکن فرصت دارد محترمانه صحبت کند و از تحلیل خود دفاع کند. سپس رأی‌گیری طبق اعلام گرداننده انجام می‌شود و نتیجه به همه اعلام می‌گردد.",
        "پس از خروج از بازی" to "بازیکنی که از بازی خارج شده است نباید اطلاعات نقش‌ها، تصمیم‌های شب یا نتیجه‌های پنهان را به بازیکنان داخل بازی منتقل کند.",
        "رفتار منصفانه" to "استفاده از حساب جایگزین برای تقلب، هماهنگی خارج از بازی، توهین، تهدید، انتشار اطلاعات خصوصی و سوءاستفاده از باگ‌ها ممنوع است. تخلف می‌تواند باعث محدودیت حساب شود.",
        "اختیار گرداننده" to "گرداننده مسئول اجرای منظم مراحل، اعلام زمان‌ها و حل اختلاف‌هاست. همه بازیکنان باید از قوانین اعلام‌شده پیش از شروع همان مسابقه پیروی کنند."
    )
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Column(
            Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 10.dp),
            verticalArrangement = Arrangement.spacedBy(11.dp)
        ) {
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(22.dp),
                colors = CardDefaults.cardColors(containerColor = LobbyPanel),
                border = androidx.compose.foundation.BorderStroke(1.3.dp, LobbyTeal.copy(alpha = 0.72f))
            ) {
                Column(Modifier.fillMaxWidth().padding(19.dp), verticalArrangement = Arrangement.spacedBy(7.dp)) {
                    Text("MAFIA ONLINE  /  PLAYER GUIDE", color = LobbyTeal.copy(alpha = 0.9f), fontSize = 9.sp,
                        fontWeight = FontWeight.Bold, letterSpacing = 1.2.sp)
                    Text("قوانین و مقررات", color = White, fontSize = 25.sp, fontWeight = FontWeight.Black)
                    Text("راهنمای رسمی رفتار و اجرای مسابقه", color = LobbyTeal, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                    Spacer(Modifier.height(2.dp))
                    Text("رعایت این اصول برای تمام بازیکنان الزامی است. پیش از ورود به هر مسابقه، این موارد را با دقت مطالعه کنید.",
                        color = White.copy(alpha = 0.78f), fontSize = 12.sp, lineHeight = 20.sp)
                }
            }
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("۷ اصل اصلی", "بازی منصفانه", "احترام متقابل").forEach { label ->
                    Surface(
                        modifier = Modifier.weight(1f),
                        shape = RoundedCornerShape(11.dp),
                        color = LobbyPanel,
                        border = androidx.compose.foundation.BorderStroke(1.dp, LobbyBlue.copy(alpha = 0.5f))
                    ) {
                        Text(label, color = White.copy(alpha = 0.82f), fontSize = 9.sp, textAlign = TextAlign.Center,
                            modifier = Modifier.padding(vertical = 9.dp, horizontal = 3.dp))
                    }
                }
            }
            sections.forEachIndexed { index, section ->
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(17.dp),
                    colors = CardDefaults.cardColors(containerColor = LobbyPanel),
                    border = androidx.compose.foundation.BorderStroke(1.dp, LobbyTeal.copy(alpha = 0.28f))
                ) {
                    Row(Modifier.fillMaxWidth().padding(15.dp), horizontalArrangement = Arrangement.spacedBy(12.dp),
                        verticalAlignment = androidx.compose.ui.Alignment.Top) {
                        Box(
                            Modifier.size(34.dp).clip(RoundedCornerShape(11.dp))
                                .background(androidx.compose.ui.graphics.Brush.verticalGradient(listOf(LobbyBlue, LobbyTeal.copy(alpha = 0.65f)))),
                            contentAlignment = androidx.compose.ui.Alignment.Center
                        ) {
                            Text("%02d".format(index + 1), color = White, fontSize = 12.sp, fontWeight = FontWeight.Black)
                        }
                        Column(Modifier.weight(1f)) {
                            Text(section.first, color = LobbyTeal, fontSize = 14.sp, fontWeight = FontWeight.Bold)
                            Spacer(Modifier.height(6.dp))
                            Text(section.second, color = White.copy(alpha = 0.86f), fontSize = 12.sp, lineHeight = 21.sp)
                        }
                    }
                }
            }
            Card(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(15.dp),
                colors = CardDefaults.cardColors(containerColor = LobbyPanelAlt),
                border = androidx.compose.foundation.BorderStroke(1.dp, LobbyTeal.copy(alpha = 0.6f))
            ) {
                Text("توجه: قوانین اختصاصی هر اتاق و نقش‌ها ممکن است پیش از شروع مسابقه توسط گرداننده اعلام شود.",
                    color = LobbySilver, fontSize = 11.sp, lineHeight = 19.sp,
                    modifier = Modifier.padding(14.dp))
            }
        }
    }
}

@Composable
private fun PremiumHomeIcon(color: Color) {
    Canvas(modifier = Modifier.size(26.dp)) {
        val w = size.width
        val h = size.height
        val outline = Path().apply {
            moveTo(w * 0.10f, h * 0.47f)
            lineTo(w * 0.50f, h * 0.12f)
            lineTo(w * 0.90f, h * 0.47f)
            moveTo(w * 0.23f, h * 0.40f)
            lineTo(w * 0.23f, h * 0.88f)
            lineTo(w * 0.77f, h * 0.88f)
            lineTo(w * 0.77f, h * 0.40f)
        }
        drawPath(
            path = outline,
            color = color,
            style = Stroke(width = w * 0.095f, cap = StrokeCap.Round, join = StrokeJoin.Round)
        )
        drawLine(color, Offset(w * 0.43f, h * 0.88f), Offset(w * 0.43f, h * 0.64f), strokeWidth = w * 0.085f, cap = StrokeCap.Round)
        drawLine(color, Offset(w * 0.43f, h * 0.64f), Offset(w * 0.57f, h * 0.64f), strokeWidth = w * 0.085f, cap = StrokeCap.Round)
        drawLine(color, Offset(w * 0.57f, h * 0.64f), Offset(w * 0.57f, h * 0.88f), strokeWidth = w * 0.085f, cap = StrokeCap.Round)
        drawCircle(color = color, radius = w * 0.035f, center = Offset(w * 0.66f, h * 0.55f))
    }
}

private val LobbyBackground = Color(0xFFF7F5FC)
private val LobbyPanel = Color(0xFFFFFFFF)
private val LobbyPanelAlt = Color(0xFFF0EAFE)
private val LobbyTeal = Color(0xFF6D28D9)
private val LobbyBlue = Color(0xFF8B5CF6)
private val LobbySilver = Color(0xFF302442)

@Composable
private fun LobbyActionTile(title: String, subtitle: String, symbol: String, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Card(onClick = onClick, modifier = modifier.mafiaGlassSurface(), shape = RoundedCornerShape(17.dp),
        colors = CardDefaults.cardColors(containerColor = Color.Transparent),
        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp)) {
        Row(Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 13.dp),
            verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            Box(Modifier.size(42.dp).clip(RoundedCornerShape(13.dp))
                .background(androidx.compose.ui.graphics.Brush.linearGradient(listOf(LobbyBlue, LobbyTeal.copy(alpha = 0.48f)))),
                contentAlignment = androidx.compose.ui.Alignment.Center) {
                Text(symbol, color = Color.White, fontSize = 21.sp, fontWeight = FontWeight.Black)
            }
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                Text(title, color = LobbySilver, fontSize = 14.sp, fontWeight = FontWeight.Bold)
                Text(subtitle, color = LobbySilver.copy(alpha = 0.62f), fontSize = 10.sp, lineHeight = 14.sp)
            }
            Text("‹", color = LobbyTeal, fontSize = 25.sp, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun HomePage(settings: AppSettings, session: LoginSession, profile: MafiaPerformanceProfile, onNavigate: (String) -> Unit) {
    val context = androidx.compose.ui.platform.LocalContext.current
    var selectedTab by remember { mutableStateOf("سرگرمی‌ها") }
    var searchText by remember { mutableStateOf("") }
    val gold = Color(0xFF6D28D9)
    val purple = Color(0xFF7C3AED)
    val panel = Color(0xFFFFFFFF)
    val white = Color(0xFF302442)
    val home = settings.homeLayout

    @Composable
    fun HomeGameCard(title: String, subtitle: String, symbol: String, modifier: Modifier = Modifier, featured: Boolean = false, onClick: () -> Unit) {
        Card(
            onClick = onClick,
            modifier = modifier.height(if (featured) 150.dp else 118.dp),
            shape = RoundedCornerShape(20.dp),
            colors = CardDefaults.cardColors(containerColor = if (featured) Color(0xFFF0EAFE) else panel),
            border = androidx.compose.foundation.BorderStroke(if (featured) 1.5.dp else 1.dp, if (featured) purple.copy(alpha = .8f) else gold.copy(alpha = .24f)),
            elevation = CardDefaults.cardElevation(defaultElevation = 3.dp)
        ) {
            Box(Modifier.fillMaxSize()) {
                Box(Modifier.align(androidx.compose.ui.Alignment.TopEnd).size(if (featured) 116.dp else 82.dp)
                    .clip(RoundedCornerShape(bottomStart = 80.dp)).background(purple.copy(alpha = .13f)))
                Column(Modifier.fillMaxSize().padding(13.dp), verticalArrangement = Arrangement.SpaceBetween) {
                    Text(symbol, color = gold, fontSize = if (featured) 34.sp else 27.sp, fontWeight = FontWeight.Black)
                    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text(title, color = white, fontSize = if (featured) 17.sp else 14.sp, fontWeight = FontWeight.ExtraBold)
                        Text(subtitle, color = white.copy(alpha = .62f), fontSize = 10.sp, maxLines = 2)
                    }
                }
                Text("‹", color = gold, fontSize = 25.sp, modifier = Modifier.align(androidx.compose.ui.Alignment.BottomStart).padding(10.dp))
            }
        }
    }

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Column(
            Modifier.fillMaxSize().background(Color.Transparent).verticalScroll(rememberScrollState())
                .padding(horizontal = 14.dp, vertical = 9.dp),
            verticalArrangement = Arrangement.spacedBy(15.dp)
        ) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Surface(
                    modifier = Modifier.size(43.dp).clickable { onNavigate("پروفایل") },
                    shape = androidx.compose.foundation.shape.CircleShape, color = panel,
                    border = androidx.compose.foundation.BorderStroke(1.dp, gold.copy(alpha = .55f))
                ) { Box(contentAlignment = androidx.compose.ui.Alignment.Center) { Text("♟", color = gold, fontSize = 22.sp) } }
                Column(Modifier.weight(1f).padding(horizontal = 11.dp), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                    Text(settings.appName, color = white, fontSize = 19.sp, fontWeight = FontWeight.Black)
                    Text("دورهمی‌های مافیا، هر زمان و هرجا", color = white.copy(alpha = .55f), fontSize = 10.sp)
                }
                Surface(
                    modifier = Modifier.size(40.dp).clickable { onNavigate("چت") },
                    shape = androidx.compose.foundation.shape.CircleShape, color = panel
                ) { Box(contentAlignment = androidx.compose.ui.Alignment.Center) { Text("◉", color = gold, fontSize = 21.sp) } }
            }

            OutlinedTextField(
                value = searchText, onValueChange = { searchText = it },
                modifier = Modifier.fillMaxWidth().heightIn(min = 50.dp),
                placeholder = { Text("جست‌وجوی بازی یا جمع...", color = white.copy(alpha = .42f), fontSize = 12.sp) },
                leadingIcon = { Text("⌕", color = gold, fontSize = 22.sp) },
                singleLine = true, shape = RoundedCornerShape(16.dp),
                colors = OutlinedTextFieldDefaults.colors(
                    focusedTextColor = white, unfocusedTextColor = white,
                    focusedBorderColor = purple, unfocusedBorderColor = white.copy(alpha = .16f),
                    cursorColor = gold
                )
            )

            Row(Modifier.fillMaxWidth().background(panel, RoundedCornerShape(16.dp)).padding(4.dp), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                listOf("سرگرمی‌ها", "جمع‌ها").forEach { tab ->
                    val active = selectedTab == tab
                    Surface(
                        modifier = Modifier.weight(1f).height(39.dp).clickable { selectedTab = tab },
                        shape = RoundedCornerShape(12.dp), color = if (active) purple else Color.Transparent
                    ) {
                        Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                            Text(tab, color = if (active) Color.White else white.copy(alpha = .65f), fontSize = 13.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }

            if (selectedTab == "سرگرمی‌ها") {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("بزن بریم بازی!", color = white, fontSize = 19.sp, fontWeight = FontWeight.Black)
                    Text("اتاق موردعلاقه‌ات را انتخاب کن و وارد رقابت شو.", color = white.copy(alpha = .58f), fontSize = 11.sp)
                }
                if (home.showRoomEntry) {
                    Card(
                        onClick = { onNavigate("انتخاب بازی") },
                        modifier = Modifier.fillMaxWidth().height(166.dp),
                        shape = RoundedCornerShape(23.dp),
                        colors = CardDefaults.cardColors(containerColor = Color(0xFFF0EAFE)),
                        border = androidx.compose.foundation.BorderStroke(1.5.dp, purple.copy(alpha = .85f))
                    ) {
                        Box(Modifier.fillMaxSize().background(androidx.compose.ui.graphics.Brush.horizontalGradient(listOf(Color(0xFF7C3AED), Color(0xFF8B5CF6))))) {
                            Text("♟", color = gold.copy(alpha = .22f), fontSize = 100.sp, modifier = Modifier.align(androidx.compose.ui.Alignment.CenterEnd).padding(end = 15.dp))
                            Column(Modifier.fillMaxSize().padding(18.dp), verticalArrangement = Arrangement.SpaceBetween) {
                                Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
                                    Text("MAFIA ONLINE", color = gold, fontSize = 11.sp, fontWeight = FontWeight.Black)
                                    Text("بازی مافیا", color = white, fontSize = 23.sp, fontWeight = FontWeight.Black)
                                    Text("اتاق بساز، به جمع بازیکنان بپیوند و بازی را شروع کن.", color = white.copy(alpha = .7f), fontSize = 11.sp)
                                }
                                Surface(shape = RoundedCornerShape(12.dp), color = gold) {
                                    Text("ورود به بازی  ←", color = Color(0xFF4C1D95), fontSize = 12.sp, fontWeight = FontWeight.Black,
                                        modifier = Modifier.padding(horizontal = 15.dp, vertical = 8.dp))
                                }
                            }
                        }
                    }
                }
                Text("بازی‌های آنلاین", color = white, fontSize = 16.sp, fontWeight = FontWeight.ExtraBold)
                val query = searchText.trim()
                val games = listOf(
                    Triple("بازی سریع", "پیدا کردن اتاق و ورود سریع", "⚡"),
                    Triple("اتاق‌های آنلاین", "مشاهده و پیوستن به اتاق‌ها", "◎"),
                    Triple("بازی دوستانه", "ساخت اتاق و دعوت از دوستان", "♧"),
                    Triple("سناریوهای مافیا", "آشنایی با سبک‌های بازی", "♛")
                ).filter { query.isBlank() || it.first.contains(query) || it.second.contains(query) }
                games.chunked(2).forEach { pair ->
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        pair.forEach { item ->
                            HomeGameCard(item.first, item.second, item.third, Modifier.weight(1f)) {
                                when (item.first) {
                                    "سناریوهای مافیا" -> onNavigate("سناریوها")
                                    else -> onNavigate(if (item.first == "بازی دوستانه") "بازی" else "انتخاب بازی")
                                }
                            }
                        }
                        if (pair.size == 1) Spacer(Modifier.weight(1f))
                    }
                }
                if (games.isEmpty()) Text("موردی با این نام پیدا نشد.", color = white.copy(alpha = .55f), fontSize = 12.sp)
            } else {
                Column(verticalArrangement = Arrangement.spacedBy(7.dp)) {
                    Text("جمع‌ها و دوستان", color = white, fontSize = 19.sp, fontWeight = FontWeight.Black)
                    Text("با بازیکنان دیگر گفتگو کن و برای بازی گروهی هماهنگ شو.", color = white.copy(alpha = .58f), fontSize = 11.sp)
                }
                HomeGameCard("پیام‌رسان", "گفتگو با دوستان و بازیکنان", "✉", Modifier.fillMaxWidth(), featured = true) { onNavigate("چت") }
                HomeGameCard("دعوت از دوستان", "دوستانت را به Mafia Online دعوت کن", "＋", Modifier.fillMaxWidth()) {
                    val invite = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(android.content.Intent.EXTRA_TEXT, "به Mafia Online بپیوند و در بازی‌های مافیا شرکت کن!")
                    }
                    context.startActivity(android.content.Intent.createChooser(invite, "دعوت دوستان"))
                }
            }

            if (home.showProfile) {
                Surface(
                    modifier = Modifier.fillMaxWidth().clickable { onNavigate("پروفایل") },
                    color = panel, shape = RoundedCornerShape(17.dp),
                    border = androidx.compose.foundation.BorderStroke(1.dp, gold.copy(alpha = .28f))
                ) {
                    Row(Modifier.padding(14.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                        Text("👤", fontSize = 22.sp)
                        Column(Modifier.weight(1f).padding(horizontal = 10.dp)) {
                            Text("پروفایل من", color = white, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                            Text("مشاهده و ویرایش حساب کاربری", color = white.copy(alpha = .55f), fontSize = 10.sp)
                        }
                        Text("‹", color = gold, fontSize = 22.sp)
                    }
                }
            }
            if (home.showTopRules || home.showRulesTile) {
                Text("با احترام و رعایت قوانین، بازی بهتری می‌سازیم.", color = white.copy(alpha = .42f), fontSize = 10.sp,
                    modifier = Modifier.fillMaxWidth().clickable { onNavigate("قوانین") }.padding(vertical = 5.dp), textAlign = TextAlign.Center)
            }
        }
    }
}
@Composable
private fun HomeQuickTile(title: String, symbol: String, modifier: Modifier = Modifier, accent: Color = Color(0xFFE5BD70), onClick: () -> Unit) {
    Surface(
        modifier = modifier.height(94.dp).clickable(onClick = onClick),
        color = Color(0xFFFFFFFF),
        shape = RoundedCornerShape(17.dp),
        border = androidx.compose.foundation.BorderStroke(1.dp, accent.copy(alpha = .32f))
    ) {
        Column(Modifier.fillMaxSize().padding(8.dp),
            horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center) {
            Text(symbol, color = accent, fontSize = 24.sp, fontWeight = FontWeight.Bold)
            Text(title, color = Color(0xFF302442), fontSize = 12.sp, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun AnnouncementsPage(session: LoginSession) {
    var announcements by remember(session.uid) { mutableStateOf<List<PublicAnnouncement>>(emptyList()) }
    var loading by remember { mutableStateOf(true) }
    var error by remember { mutableStateOf("") }
    LaunchedEffect(session.uid) {
        loading = true
        try { announcements = withContext(Dispatchers.IO) { fetchPublicAnnouncements() }; error = "" }
        catch (e: Exception) { error = e.message ?: "دریافت اعلان‌ها ناموفق بود." }
        loading = false
    }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(8.dp),
        verticalArrangement = Arrangement.spacedBy(11.dp)) {
        Text("اعلان‌ها و اطلاعیه‌ها", color = LobbySilver, fontSize = 23.sp, fontWeight = FontWeight.Black)
        Text("آخرین خبرها و پیام‌های رسمی MafiaOnline", color = LobbyTeal, fontSize = 12.sp)
        if (loading) CircularProgressIndicator(color = LobbyTeal)
        if (error.isNotBlank()) Text(error, color = Color(0xFFFF9C9C), fontSize = 12.sp)
        if (!loading && announcements.isEmpty() && error.isBlank()) {
            Card(colors = CardDefaults.cardColors(containerColor = LobbyPanel), shape = RoundedCornerShape(16.dp)) {
                Text("اعلان جدیدی وجود ندارد.", color = LobbySilver, modifier = Modifier.padding(18.dp))
            }
        }
        announcements.forEach { item ->
            Card(modifier = Modifier.fillMaxWidth(), colors = CardDefaults.cardColors(containerColor = LobbyPanel),
                shape = RoundedCornerShape(17.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp,
                    if (item.type == "warning") Color(0xFFE6A35C) else LobbyTeal.copy(alpha = 0.42f))) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(7.dp)) {
                    Text((if (item.type == "warning") "⚠  " else "◉  ") + item.title,
                        color = if (item.type == "warning") Color(0xFFFFC078) else LobbyTeal,
                        fontWeight = FontWeight.Bold, fontSize = 15.sp)
                    Text(item.message, color = LobbySilver.copy(alpha = 0.88f), fontSize = 13.sp, lineHeight = 21.sp)
                }
            }
        }
    }
}

@Composable
private fun ScenariosPage() {
    val scenarios = listOf(
        Triple("سناریوی کلاسیک", "نسخه پایه با دو گروه شهروند و مافیا؛ مناسب شروع بازی.", "♟"),
        Triple("سناریوی شب‌های رازآلود", "تمرکز بر گفت‌وگو، تحلیل و تصمیم‌گیری گروهی.", "☾"),
        Triple("سناریوی حرفه‌ای", "برای بازیکنانی که با نقش‌ها و روند بازی آشنا هستند.", "♛"),
        Triple("سناریوهای ویژه", "بخش معرفی حالت‌های ویژه و سناریوهای مناسب رویدادها.", "✦")
    )
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(8.dp),
        verticalArrangement = Arrangement.spacedBy(11.dp)) {
        Text("سناریوهای مافیا", color = LobbySilver, fontSize = 23.sp, fontWeight = FontWeight.Black)
        Text("با فضای داستانی و سبک دلخواهت آشنا شو.", color = LobbyTeal, fontSize = 12.sp)
        scenarios.forEach { item ->
            Card(modifier = Modifier.fillMaxWidth(), colors = CardDefaults.cardColors(containerColor = LobbyPanel),
                shape = RoundedCornerShape(18.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, LobbyTeal.copy(alpha = 0.34f))) {
                Row(Modifier.padding(16.dp), horizontalArrangement = Arrangement.spacedBy(13.dp),
                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Box(Modifier.size(48.dp).clip(RoundedCornerShape(14.dp))
                        .background(androidx.compose.ui.graphics.Brush.linearGradient(listOf(LobbyBlue, LobbyTeal.copy(alpha = 0.4f)))),
                        contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text(item.third, color = Color.White, fontSize = 25.sp)
                    }
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text(item.first, color = LobbyTeal, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                        Text(item.second, color = LobbySilver.copy(alpha = 0.82f), fontSize = 12.sp, lineHeight = 19.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun TutorialPage() {
    val lessons = listOf(
        "آشنایی با نقش‌ها" to "هر بازیکن یک نقش دریافت می‌کند. نقش و هدف خود را با دقت بخوان و اطلاعات محرمانه را فقط در زمان مجاز استفاده کن.",
        "چرخه شب و روز" to "گرداننده آغاز شب و روز را اعلام می‌کند. در هر مرحله فقط مطابق نوبت و دستورهای همان مسابقه عمل کن.",
        "گفت‌وگو و تحلیل" to "در روز با احترام صحبت کن، دلیل و شواهد خود را توضیح بده و به تحلیل دیگر بازیکنان گوش کن.",
        "رأی‌گیری و پایان مسابقه" to "رأی‌ها طبق روش اعلام‌شده ثبت می‌شوند. نتیجه و پایان بازی را گرداننده یا سامانه اعلام می‌کند.",
        "بازی منصفانه" to "از توهین، افشای اطلاعات خصوصی، تقلب و هماهنگی خارج از قواعد مسابقه خودداری کن."
    )
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(8.dp),
        verticalArrangement = Arrangement.spacedBy(11.dp)) {
        Text("آموزش بازی", color = LobbySilver, fontSize = 23.sp, fontWeight = FontWeight.Black)
        Text("راهنمای کوتاه برای بازیکنان تازه‌وارد", color = LobbyTeal, fontSize = 12.sp)
        lessons.forEachIndexed { index, lesson ->
            Card(modifier = Modifier.fillMaxWidth(), colors = CardDefaults.cardColors(containerColor = LobbyPanel),
                shape = RoundedCornerShape(17.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, LobbyTeal.copy(alpha = 0.3f))) {
                Row(Modifier.padding(15.dp), horizontalArrangement = Arrangement.spacedBy(12.dp),
                    verticalAlignment = androidx.compose.ui.Alignment.Top) {
                    Box(Modifier.size(34.dp).clip(RoundedCornerShape(11.dp)).background(LobbyBlue),
                        contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text((index + 1).toString(), color = Color.White, fontWeight = FontWeight.Black)
                    }
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text(lesson.first, color = LobbyTeal, fontSize = 14.sp, fontWeight = FontWeight.Bold)
                        Text(lesson.second, color = LobbySilver.copy(alpha = 0.86f), fontSize = 12.sp, lineHeight = 20.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun GameHubPage(settings: AppSettings, onBack: () -> Unit, onNavigate: (String) -> Unit) {
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 8.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(13.dp)) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                    Text("شروع بازی", color = LobbySilver, fontSize = 25.sp, fontWeight = FontWeight.Black)
                    Text("حالت موردنظرت را انتخاب کن", color = LobbyTeal, fontSize = 12.sp)
                }
                Text("بازگشت", color = LobbyTeal, fontSize = 13.sp,
                    modifier = Modifier.clickable { onBack() }.padding(9.dp))
            }
            Card(onClick = { onNavigate("بازی") }, modifier = Modifier.fillMaxWidth().height(112.dp),
                colors = CardDefaults.cardColors(containerColor = LobbyPanelAlt), shape = RoundedCornerShape(20.dp),
                border = androidx.compose.foundation.BorderStroke(1.5.dp, LobbyTeal)) {
                Row(Modifier.fillMaxSize().padding(17.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Text("♟", color = LobbyTeal, fontSize = 36.sp)
                    Spacer(Modifier.width(15.dp))
                    Column(Modifier.weight(1f)) {
                        Text("بازی خصوصی", color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Black)
                        Text("ساخت اتاق و دعوت از دوستان", color = LobbySilver.copy(alpha = 0.72f), fontSize = 11.sp)
                    }
                    Text("‹", color = LobbyTeal, fontSize = 28.sp)
                }
            }
            Card(onClick = { onNavigate("بازی") }, modifier = Modifier.fillMaxWidth().height(100.dp),
                colors = CardDefaults.cardColors(containerColor = LobbyPanel), shape = RoundedCornerShape(18.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, LobbyBlue.copy(alpha = 0.8f))) {
                Row(Modifier.fillMaxSize().padding(16.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Text("◎", color = LobbyTeal, fontSize = 32.sp)
                    Spacer(Modifier.width(15.dp))
                    Column(Modifier.weight(1f)) {
                        Text("اتاق‌های آنلاین", color = LobbySilver, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                        Text("مشاهده و پیوستن به اتاق‌ها", color = LobbySilver.copy(alpha = 0.68f), fontSize = 11.sp)
                    }
                    Text("‹", color = LobbyTeal, fontSize = 26.sp)
                }
            }
            Card(modifier = Modifier.fillMaxWidth(), colors = CardDefaults.cardColors(containerColor = LobbyBackground),
                shape = RoundedCornerShape(16.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, LobbySilver.copy(alpha = 0.22f))) {
                Text("حالت داستان آفلاین در نسخه بعدی به‌صورت مستقل اضافه می‌شود.",
                    color = LobbySilver.copy(alpha = 0.75f), fontSize = 11.sp, modifier = Modifier.padding(14.dp))
            }
        }
    }
}

@Composable
private fun GameModeCard(
    title: String,
    subtitle: String,
    symbol: String,
    bannerUrl: String,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    var bannerBitmap by remember(bannerUrl) { mutableStateOf<androidx.compose.ui.graphics.ImageBitmap?>(null) }
    LaunchedEffect(bannerUrl) {
        bannerBitmap = if (bannerUrl.isBlank()) null else withContext(Dispatchers.IO) {
            try {
                (URL(bannerUrl).openConnection() as HttpURLConnection).run {
                    connectTimeout = 10000
                    readTimeout = 10000
                    inputStream.use { android.graphics.BitmapFactory.decodeStream(it)?.asImageBitmap() }
                }
            } catch (_: Exception) { null }
        }
    }
    Card(
        onClick = onClick,
        modifier = modifier.fillMaxHeight(),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = Color(0xFFF0EAFE)),
        border = androidx.compose.foundation.BorderStroke(1.dp, Gold.copy(alpha = 0.52f)),
        elevation = CardDefaults.cardElevation(defaultElevation = 8.dp)
    ) {
        Column(Modifier.fillMaxSize()) {
            Box(
                Modifier.fillMaxWidth().weight(0.58f)
                    .background(
                        androidx.compose.ui.graphics.Brush.horizontalGradient(
                            listOf(Color(0xFF47216B), Color(0xFFFFFFFF), Color(0xFF302044))
                        )
                    )
            ) {
                if (bannerBitmap != null) {
                    Image(bitmap = bannerBitmap!!, contentDescription = "بنر $title",
                        modifier = Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
                    Box(Modifier.fillMaxSize().background(Color(0x55090012)))
                } else {
                    Text("جایگاه بنر اختصاصی", color = White.copy(alpha = 0.52f), fontSize = 10.sp,
                        modifier = Modifier.align(androidx.compose.ui.Alignment.Center))
                }
                Surface(
                    modifier = Modifier.align(androidx.compose.ui.Alignment.TopStart).padding(9.dp),
                    shape = RoundedCornerShape(11.dp),
                    color = Color(0xB5100B18),
                    border = androidx.compose.foundation.BorderStroke(1.dp, Gold.copy(alpha = 0.65f))
                ) {
                    Text(symbol, color = Gold, fontSize = 20.sp,
                        modifier = Modifier.padding(horizontal = 11.dp, vertical = 4.dp))
                }
            }
            Column(
                Modifier.fillMaxWidth().weight(0.42f).padding(horizontal = 11.dp, vertical = 8.dp),
                verticalArrangement = Arrangement.Center
            ) {
                Text(title, color = White, fontSize = 14.sp, fontWeight = FontWeight.ExtraBold, maxLines = 1)
                Spacer(Modifier.height(4.dp))
                Text(subtitle, color = White.copy(alpha = 0.62f), fontSize = 10.sp, lineHeight = 14.sp, maxLines = 2)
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
fun RoomsPage(session: LoginSession, context: android.content.Context, settings: AppSettings, onOpenVoiceRoom: (OnlineRoom) -> Unit) {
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

    fun performRoomAction(path: String, body: JSONObject? = null, successMessage: String, onSuccess: (() -> Unit)? = null) {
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
                    onSuccess?.invoke()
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
        Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(22.dp), colors = CardDefaults.cardColors(containerColor = Color(0xFFFFFFFF))) {
            Column(Modifier.fillMaxWidth().padding(24.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                Text("♟", fontSize = 38.sp, color = Neon)
                Spacer(Modifier.height(10.dp))
                Text("اتاق‌های بازی غیرفعال هستند", color = Color(0xFF302442), fontSize = 18.sp, fontWeight = FontWeight.Bold)
                Text("مدیر برنامه دسترسی به بخش بازی را موقتاً بسته است.", color = Color(0xFF625873), fontSize = 12.sp)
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
            colors = CardDefaults.cardColors(containerColor = Color(0xFFF0EAFE)),
            border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.55f))
        ) {
            Column(Modifier.fillMaxWidth().padding(20.dp)) {
                Text("♟  MAFIA ARENA", color = Gold, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(9.dp))
                Text("اتاق‌های آنلاین مافیا", color = Color(0xFF302442), fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
                Spacer(Modifier.height(6.dp))
                Text("اتاق بساز، دوستانت را دعوت کن یا به یک بازی بپیوند.",
                    color = Color(0xFF625873), fontSize = 12.sp)
                Spacer(Modifier.height(15.dp))
                MafiaAnimatedButton(
                    onClick = { showCreateDialog = true; notice = ""; error = "" },
                    enabled = !busy && settings.allowRoomCreation,
                    modifier = Modifier.fillMaxWidth().height(50.dp),
                    shape = RoundedCornerShape(16.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = Purple)
                ) {
                    Text(if (settings.allowRoomCreation) "＋  ساخت اتاق جدید" else "ساخت اتاق غیرفعال است", color = Color.White, fontWeight = FontWeight.Bold)
                }
            }
        }

        Row(Modifier.fillMaxWidth().padding(bottom = 10.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Text("اتاق‌های فعال", color = Color(0xFF302442), fontSize = 18.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.weight(1f))
            Text("${rooms.size} اتاق", color = Neon, fontSize = 12.sp)
            IconButton(onClick = { refreshRooms() }, enabled = !busy) {
                Text("↻", color = Neon, fontSize = 22.sp)
            }
        }

        if (busy) LinearProgressIndicator(Modifier.fillMaxWidth(), color = Neon, trackColor = Color(0xFFD9CCF2))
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
                colors = CardDefaults.cardColors(containerColor = Color(0xFFFFFFFF))
            ) {
                Column(Modifier.fillMaxWidth().padding(22.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                    Text("♟", fontSize = 34.sp)
                    Spacer(Modifier.height(8.dp))
                    Text("هنوز اتاق فعالی وجود ندارد", color = Color(0xFF302442), fontWeight = FontWeight.Bold)
                    Text("اولین اتاق را بساز و دوستانت را دعوت کن.", color = Color(0xFF625873), fontSize = 11.sp)
                }
            }
        }

        rooms.forEach { room ->
            val isMember = room.players.contains(session.uid)
            val isHost = room.hostUid == session.uid
            Card(
                modifier = Modifier.fillMaxWidth().padding(vertical = 6.dp),
                shape = RoundedCornerShape(22.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xFFFFFFFF)),
                border = androidx.compose.foundation.BorderStroke(1.dp, if (isMember) Neon.copy(alpha = 0.55f) else Purple.copy(alpha = 0.35f))
            ) {
                Column(Modifier.fillMaxWidth().padding(16.dp)) {
                    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                        Surface(shape = RoundedCornerShape(14.dp), color = Purple.copy(alpha = 0.20f)) {
                            Text("♟", fontSize = 22.sp, modifier = Modifier.padding(horizontal = 13.dp, vertical = 10.dp), color = Neon)
                        }
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(room.name, color = Color(0xFF302442), fontSize = 16.sp, fontWeight = FontWeight.Bold)
                            Text("سازنده: ${room.hostNickname}", color = Color(0xFF625873), fontSize = 11.sp)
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
                        color = Neon, trackColor = Color(0xFF302442).copy(alpha = 0.10f)
                    )
                    Spacer(Modifier.height(12.dp))
                    if (isMember && isHost && room.status == "waiting") {
                        Spacer(Modifier.height(8.dp))
                        MafiaAnimatedButton(
                            onClick = {
                                performRoomAction(
                                    "/rooms/${room.id}?action=start",
                                    successMessage = "بازی شروع شد؛ نقش مخفی تو آماده است.",
                                    onSuccess = { onOpenVoiceRoom(room) }
                                )
                            },
                            enabled = !busy && room.playerCount >= 4,
                            modifier = Modifier.fillMaxWidth().height(46.dp),
                            shape = RoundedCornerShape(13.dp),
                            colors = ButtonDefaults.buttonColors(containerColor = Purple)
                        ) {
                            Text(
                                if (room.playerCount < 4) "برای شروع حداقل ۴ بازیکن لازم است" else "شروع بازی مافیا",
                                color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp
                            )
                        }
                    }
                    if (isMember && room.status == "active") {
                        Spacer(Modifier.height(8.dp))
                        MafiaAnimatedButton(
                            onClick = { onOpenVoiceRoom(room) },
                            modifier = Modifier.fillMaxWidth().height(46.dp),
                            shape = RoundedCornerShape(13.dp),
                            colors = ButtonDefaults.buttonColors(containerColor = Purple)
                        ) {
                            Text("ورود به بازی در حال اجرا", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        if (isMember) {
                            OutlinedButton(
                                onClick = { performRoomAction("/rooms/${room.id}?action=leave", successMessage = if (isHost) "اتاق بسته شد." else "از اتاق خارج شدی.") },
                                enabled = !busy,
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(13.dp)
                            ) { Text(if (isHost) "بستن اتاق" else "خروج از اتاق", color = Color.White, fontSize = 12.sp) }
                        } else {
                            MafiaAnimatedButton(
                                onClick = { performRoomAction("/rooms/${room.id}?action=join", successMessage = "با موفقیت وارد اتاق شدی.") },
                                enabled = !busy && settings.allowRoomJoining && room.playerCount < room.capacity,
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(13.dp),
                                colors = ButtonDefaults.buttonColors(containerColor = Purple)
                            ) { Text(when { !settings.allowRoomJoining -> "ورود غیرفعال"; room.playerCount >= room.capacity -> "ظرفیت تکمیل"; else -> "ورود به اتاق" }, color = Color(0xFF302442), fontSize = 12.sp) }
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
        Text("فهرست اتاق‌ها هر ۵ ثانیه از سرور به‌روزرسانی می‌شود.", color = Color(0xFF302442).copy(alpha = 0.45f), fontSize = 10.sp,
            modifier = Modifier.padding(top = 12.dp))
    }

    if (showCreateDialog) {
        AlertDialog(
            onDismissRequest = { if (!busy) showCreateDialog = false },
            containerColor = Color(0xFFF0EAFE),
            title = { Text("ساخت اتاق آنلاین", color = Color(0xFF302442), fontWeight = FontWeight.Bold) },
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
                        listOf(8, 10, 12, 16, 20).forEach { count ->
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
                MafiaAnimatedButton(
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
                TextButton(onClick = { showCreateDialog = false }, enabled = !busy) { Text("انصراف", color = Color(0xFF302442)) }
            }
        )
    }

    selectedRoom?.let { room ->
        AlertDialog(
            onDismissRequest = { selectedRoom = null },
            containerColor = Color(0xFFF0EAFE),
            title = { Text(room.name, color = Color(0xFF302442), fontWeight = FontWeight.Bold) },
            text = {
                Text("کد دعوت اتاق: ${room.id}\nسازنده: ${room.hostNickname}\nبازیکنان: ${room.playerCount} از ${room.capacity}\n\nکد اتاق را برای دوستانت بفرست تا بتوانند آن را در فهرست اتاق‌ها پیدا کنند.",
                    color = Color(0xFF302442).copy(alpha = 0.78f), lineHeight = 22.sp)
            },
            confirmButton = {
                Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    TextButton(onClick = { selectedRoom = null; onOpenVoiceRoom(room) }) {
                        Text("ورود به اتاق صوتی", color = Gold)
                    }
                    TextButton(onClick = {
                        val share = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(android.content.Intent.EXTRA_TEXT, "به اتاق ${room.name} در Mafia Online بپیوند. کد اتاق: ${room.id}")
                        }
                        context.startActivity(android.content.Intent.createChooser(share, "دعوت دوستان"))
                    }) { Text("دعوت دوستان", color = Neon) }
                }
            },
            dismissButton = {
                TextButton(onClick = { selectedRoom = null }) { Text("بستن", color = Color(0xFF302442)) }
            }
        )
    }
}


data class ChatUser(val uid: String, val nickname: String)
data class ChatConversation(val id: String, val memberIds: List<String>, val title: String, val lastMessage: String, val lastMessageAt: String)
data class ChatMessage(val id: String, val senderUid: String, val text: String, val createdAt: String)

private fun chatValue(fields: JSONObject, key: String): String =
    fields.optJSONObject(key)?.optString("stringValue", "") ?: ""
private fun chatString(value: String) = JSONObject().put("stringValue", value)
private fun chatTime(value: String) = JSONObject().put("timestampValue", value)

private fun chatCall(method: String, path: String, token: String, body: JSONObject? = null): String {
    val mask = if (method == "PATCH" && body?.optJSONObject("fields") != null)
        body.optJSONObject("fields")!!.keys().asSequence().joinToString("&") {
            "updateMask.fieldPaths=" + java.net.URLEncoder.encode(it, "UTF-8")
        } + "&" else ""
    val separator = if (path.contains("?")) "&" else "?"
    val url = URL("https://firestore.googleapis.com/v1/projects/mafia-online-2b4d6/databases/(default)/documents/" + path + separator + mask + "key=" + FIREBASE_API_KEY)
    val c = (url.openConnection() as HttpURLConnection).apply {
        requestMethod = method; connectTimeout = 15000; readTimeout = 15000
        setRequestProperty("Authorization", "Bearer " + token)
        setRequestProperty("Content-Type", "application/json")
        if (body != null) doOutput = true
    }
    return try {
        if (body != null) c.outputStream.bufferedWriter().use { it.write(body.toString()) }
        val stream = if (c.responseCode in 200..299) c.inputStream else c.errorStream
        val result = stream?.bufferedReader()?.use { it.readText() } ?: "{}"
        if (c.responseCode !in 200..299) throw IllegalStateException("خطای پیام‌رسان: " + result)
        result
    } finally { c.disconnect() }
}

private fun fetchChatUsers(session: LoginSession): List<ChatUser> {
    val docs = JSONObject(chatCall("GET", "publicProfiles?pageSize=100", session.idToken))
        .optJSONArray("documents") ?: org.json.JSONArray()
    return (0 until docs.length()).mapNotNull { i ->
        val doc = docs.optJSONObject(i) ?: return@mapNotNull null
        val uid = doc.optString("name").substringAfterLast("/")
        val nickname = chatValue(doc.optJSONObject("fields") ?: JSONObject(), "nickname")
        if (uid.isBlank() || uid == session.uid) null else ChatUser(uid, nickname.ifBlank { "کاربر مافیا" })
    }
}

private fun fetchChatConversations(session: LoginSession): List<ChatConversation> {
    val url = URL("https://firestore.googleapis.com/v1/projects/mafia-online-2b4d6/databases/(default)/documents:runQuery?key=" + FIREBASE_API_KEY)
    val body = JSONObject().put("structuredQuery", JSONObject()
        .put("from", org.json.JSONArray().put(JSONObject().put("collectionId", "conversations")))
        .put("where", JSONObject().put("fieldFilter", JSONObject()
            .put("field", JSONObject().put("fieldPath", "memberIds"))
            .put("op", "ARRAY_CONTAINS")
            .put("value", JSONObject().put("stringValue", session.uid))))
        .put("limit", 50))
    val c = (url.openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"; connectTimeout = 15000; readTimeout = 15000; doOutput = true
        setRequestProperty("Authorization", "Bearer " + session.idToken)
        setRequestProperty("Content-Type", "application/json")
    }
    val raw = try {
        c.outputStream.bufferedWriter().use { it.write(body.toString()) }
        val stream = if (c.responseCode in 200..299) c.inputStream else c.errorStream
        val result = stream?.bufferedReader()?.use { it.readText() } ?: "[]"
        if (c.responseCode !in 200..299) throw IllegalStateException("دریافت گفتگوها ناموفق بود: " + result)
        result
    } finally { c.disconnect() }
    val rows = org.json.JSONArray(raw)
    return (0 until rows.length()).mapNotNull { i ->
        val doc = rows.optJSONObject(i)?.optJSONObject("document") ?: return@mapNotNull null
        val fields = doc.optJSONObject("fields") ?: JSONObject()
        val arr = fields.optJSONObject("memberIds")?.optJSONObject("arrayValue")?.optJSONArray("values")
        val members = if (arr == null) emptyList() else (0 until arr.length()).mapNotNull { arr.optJSONObject(it)?.optString("stringValue") }
        val id = doc.optString("name").substringAfterLast("/")
        if (id.isBlank()) null else ChatConversation(id, members, chatValue(fields, "title"),
            chatValue(fields, "lastMessage"), fields.optJSONObject("lastMessageAt")?.optString("timestampValue", "") ?: "")
    }.sortedByDescending { it.lastMessageAt }
}

private fun fetchChatMessages(session: LoginSession, id: String): List<ChatMessage> {
    val docs = JSONObject(chatCall("GET", "conversations/" + id + "/messages?pageSize=100", session.idToken))
        .optJSONArray("documents") ?: org.json.JSONArray()
    return (0 until docs.length()).mapNotNull { i ->
        val doc = docs.optJSONObject(i) ?: return@mapNotNull null
        val fields = doc.optJSONObject("fields") ?: JSONObject()
        ChatMessage(doc.optString("name").substringAfterLast("/"), chatValue(fields, "senderUid"),
            chatValue(fields, "text"), fields.optJSONObject("createdAt")?.optString("timestampValue", "") ?: "")
    }.sortedBy { it.createdAt }
}

private fun createChat(session: LoginSession, other: ChatUser): ChatConversation {
    val found = fetchChatConversations(session).firstOrNull { it.memberIds.size == 2 && other.uid in it.memberIds }
    if (found != null) return found
    val id = "direct_" + java.util.UUID.randomUUID().toString().replace("-", "")
    val now = java.time.Instant.now().toString()
    val members = org.json.JSONArray().put(JSONObject().put("stringValue", session.uid)).put(JSONObject().put("stringValue", other.uid))
    val fields = JSONObject().put("type", chatString("direct"))
        .put("memberIds", JSONObject().put("arrayValue", JSONObject().put("values", members)))
        .put("createdBy", chatString(session.uid)).put("createdAt", chatTime(now))
        .put("title", chatString(other.nickname)).put("lastMessage", chatString(""))
        .put("lastMessageAt", chatTime(now)).put("lastSenderUid", chatString(session.uid))
    chatCall("PATCH", "conversations/" + id, session.idToken, JSONObject().put("fields", fields))
    return ChatConversation(id, listOf(session.uid, other.uid), other.nickname, "", now)
}

private fun sendChat(session: LoginSession, conversation: ChatConversation, message: String) {
    val clean = message.trim()
    require(clean.isNotEmpty() && clean.length <= 4000) { "پیام باید بین ۱ تا ۴۰۰۰ نویسه باشد." }
    val now = java.time.Instant.now().toString()
    val id = java.util.UUID.randomUUID().toString().replace("-", "")
    val fields = JSONObject().put("text", chatString(clean)).put("senderUid", chatString(session.uid)).put("createdAt", chatTime(now))
    chatCall("PATCH", "conversations/" + conversation.id + "/messages/" + id, session.idToken, JSONObject().put("fields", fields))
    val update = JSONObject().put("lastMessage", chatString(clean.take(2000)))
        .put("lastMessageAt", chatTime(now)).put("lastSenderUid", chatString(session.uid))
    chatCall("PATCH", "conversations/" + conversation.id, session.idToken, JSONObject().put("fields", update))
}

@Composable
fun ChatPage(session: LoginSession) {
    val scope = rememberCoroutineScope()
    var users by remember(session.uid) { mutableStateOf<List<ChatUser>>(emptyList()) }
    var conversations by remember(session.uid) { mutableStateOf<List<ChatConversation>>(emptyList()) }
    var messages by remember { mutableStateOf<List<ChatMessage>>(emptyList()) }
    var active by remember { mutableStateOf<ChatConversation?>(null) }
    var search by remember { mutableStateOf("") }
    var draft by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var selectedTab by remember { mutableStateOf("گفتگوها") }
    var showReportDialog by remember { mutableStateOf(false) }
    var reportDetails by remember { mutableStateOf("") }
    var reportCategory by remember { mutableStateOf("abuse") }
    var reportStatus by remember { mutableStateOf("") }
    var reportBusy by remember { mutableStateOf(false) }

    LaunchedEffect(session.uid) {
        busy = true
        try {
            val result = withContext(Dispatchers.IO) { Pair(fetchChatUsers(session), fetchChatConversations(session)) }
            users = result.first
            conversations = result.second
        } catch (e: Exception) { error = e.message ?: "اتصال به پیام‌رسان برقرار نشد." }
        busy = false
    }
    LaunchedEffect(active?.id) {
        val selected = active ?: return@LaunchedEffect
        while (true) {
            try {
                messages = withContext(Dispatchers.IO) { fetchChatMessages(session, selected.id) }
                error = ""
            } catch (e: Exception) { error = e.message ?: "دریافت پیام‌ها ناموفق بود." }
            kotlinx.coroutines.delay(3500)
        }
    }
    LaunchedEffect(active?.id) {
        if (active == null) {
            while (true) {
                try { conversations = withContext(Dispatchers.IO) { fetchChatConversations(session) } }
                catch (_: Exception) { }
                kotlinx.coroutines.delay(12000)
            }
        }
    }

    val ink = Color(0xFF302442)
    val muted = Color(0xFF81768F)
    val lavender = Color(0xFFF0EAFE)
    val line = Color(0xFFE7DDF7)
    val purple = Color(0xFF7540B8)

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Column(Modifier.fillMaxSize().background(Color(0xFFFAF8FE)).padding(horizontal = 14.dp, vertical = 10.dp)) {
            if (active == null) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text("پیام‌رسان", color = ink, fontSize = 25.sp, fontWeight = FontWeight.Bold)
                        Text("ارتباط با بازیکنان مافیا", color = muted, fontSize = 12.sp)
                    }
                    Box(Modifier.size(44.dp).background(lavender, androidx.compose.foundation.shape.CircleShape).clickable {
                        search = ""
                        selectedTab = "کاربران"
                    }, contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text("＋", color = purple, fontSize = 27.sp, fontWeight = FontWeight.Medium)
                    }
                }
                Spacer(Modifier.height(16.dp))
                Row(Modifier.fillMaxWidth().background(Color(0xFFF1ECF8), RoundedCornerShape(16.dp)).padding(4.dp)) {
                    listOf("گفتگوها", "کاربران").forEach { tab ->
                        Box(Modifier.weight(1f).background(
                            if (selectedTab == tab) Color.White else Color.Transparent,
                            RoundedCornerShape(12.dp)
                        ).clickable { selectedTab = tab }.padding(vertical = 11.dp),
                            contentAlignment = androidx.compose.ui.Alignment.Center) {
                            Text(tab, color = if (selectedTab == tab) purple else muted,
                                fontWeight = if (selectedTab == tab) FontWeight.Bold else FontWeight.Medium, fontSize = 14.sp)
                        }
                    }
                }
                Spacer(Modifier.height(12.dp))
                BasicTextField(search, { search = it },
                    Modifier.fillMaxWidth().background(Color.White, RoundedCornerShape(15.dp))
                        .border(1.dp, line, RoundedCornerShape(15.dp)).padding(horizontal = 14.dp, vertical = 13.dp),
                    textStyle = TextStyle(color = ink, fontSize = 14.sp), cursorBrush = SolidColor(purple),
                    decorationBox = { inner ->
                        Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                            Text("⌕", color = muted, fontSize = 20.sp)
                            Spacer(Modifier.width(8.dp))
                            Box(Modifier.weight(1f)) {
                                if (search.isEmpty()) Text(
                                    if (selectedTab == "کاربران") "جست‌وجوی بازیکن..." else "جست‌وجوی گفتگو...",
                                    color = muted, fontSize = 13.sp
                                )
                                inner()
                            }
                            if (search.isNotEmpty()) Text("×", color = muted, modifier = Modifier.clickable { search = "" })
                        }
                    })
                Spacer(Modifier.height(10.dp))

                Column(Modifier.weight(1f).fillMaxWidth().verticalScroll(rememberScrollState())) {
                    if (selectedTab == "گفتگوها") {
                        Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                            Text("آخرین گفتگوها", color = ink, fontSize = 16.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                            Text("⟳ تازه‌سازی", color = purple, fontSize = 12.sp, modifier = Modifier.clickable {
                                scope.launch {
                                    busy = true
                                    try { conversations = withContext(Dispatchers.IO) { fetchChatConversations(session) }; error = "" }
                                    catch (e: Exception) { error = e.message ?: "بروزرسانی انجام نشد." }
                                    busy = false
                                }
                            }.padding(8.dp))
                        }
                        Spacer(Modifier.height(6.dp))
                        val filtered = conversations.filter { c ->
                            val other = users.firstOrNull { it.uid in c.memberIds && it.uid != session.uid }?.nickname
                                ?: c.title.ifBlank { "گفتگوی خصوصی" }
                            other.contains(search, true) || c.lastMessage.contains(search, true)
                        }
                        filtered.forEach { conversation ->
                            val other = users.firstOrNull { it.uid in conversation.memberIds && it.uid != session.uid }?.nickname
                                ?: conversation.title.ifBlank { "گفتگوی خصوصی" }
                            Card(Modifier.fillMaxWidth().padding(vertical = 4.dp).clickable {
                                active = conversation
                                messages = emptyList()
                            }, colors = CardDefaults.cardColors(containerColor = Color.White),
                                shape = RoundedCornerShape(18.dp),
                                border = androidx.compose.foundation.BorderStroke(1.dp, line)) {
                                Row(Modifier.fillMaxWidth().padding(horizontal = 13.dp, vertical = 13.dp),
                                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                                    Box(Modifier.size(48.dp).background(lavender, androidx.compose.foundation.shape.CircleShape),
                                        contentAlignment = androidx.compose.ui.Alignment.Center) {
                                        Text(other.firstOrNull()?.toString() ?: "م", color = purple, fontSize = 20.sp, fontWeight = FontWeight.Bold)
                                    }
                                    Spacer(Modifier.width(12.dp))
                                    Column(Modifier.weight(1f)) {
                                        Text(other, color = ink, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                                        Spacer(Modifier.height(4.dp))
                                        Text(conversation.lastMessage.ifBlank { "هنوز پیامی ارسال نشده است" },
                                            color = muted, fontSize = 12.sp, maxLines = 1)
                                    }
                                    Text("›", color = purple, fontSize = 25.sp)
                                }
                            }
                        }
                        if (filtered.isEmpty() && !busy) {
                            Column(Modifier.fillMaxWidth().padding(vertical = 38.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                                Box(Modifier.size(68.dp).background(lavender, androidx.compose.foundation.shape.CircleShape), contentAlignment = androidx.compose.ui.Alignment.Center) {
                                    Text("✉", color = purple, fontSize = 30.sp)
                                }
                                Spacer(Modifier.height(12.dp))
                                Text(if (search.isBlank()) "هنوز گفتگویی نداری" else "گفتگویی پیدا نشد", color = ink, fontWeight = FontWeight.Bold)
                                Text("برای شروع، وارد بخش کاربران شو و یک بازیکن را انتخاب کن.", color = muted, fontSize = 12.sp)
                            }
                        }
                    } else {
                        Text("بازیکنان Mafia Online", color = ink, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                        Spacer(Modifier.height(7.dp))
                        users.filter { it.nickname.contains(search, true) }.forEach { user ->
                            Card(Modifier.fillMaxWidth().padding(vertical = 4.dp).clickable {
                                busy = true
                                error = ""
                                scope.launch {
                                    try {
                                        val conversation = withContext(Dispatchers.IO) { createChat(session, user) }
                                        conversations = withContext(Dispatchers.IO) { fetchChatConversations(session) }
                                        active = conversation
                                        messages = emptyList()
                                    } catch (e: Exception) { error = e.message ?: "ساخت گفتگو ناموفق بود." }
                                    busy = false
                                }
                            }, colors = CardDefaults.cardColors(containerColor = Color.White),
                                shape = RoundedCornerShape(18.dp), border = androidx.compose.foundation.BorderStroke(1.dp, line)) {
                                Row(Modifier.fillMaxWidth().padding(13.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                                    Box(Modifier.size(44.dp).background(lavender, androidx.compose.foundation.shape.CircleShape), contentAlignment = androidx.compose.ui.Alignment.Center) {
                                        Text(user.nickname.firstOrNull()?.toString() ?: "م", color = purple, fontWeight = FontWeight.Bold, fontSize = 18.sp)
                                    }
                                    Spacer(Modifier.width(11.dp))
                                    Text(user.nickname, color = ink, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                                    Text("پیام", color = purple, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                                }
                            }
                        }
                        if (users.isEmpty() && !busy) Text("کاربری برای نمایش پیدا نشد.", color = muted, modifier = Modifier.padding(18.dp))
                    }
                }
            } else {
                Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Box(Modifier.size(40.dp).background(lavender, androidx.compose.foundation.shape.CircleShape).clickable {
                        active = null
                        messages = emptyList()
                        draft = ""
                        error = ""
                    }, contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text("‹", color = purple, fontSize = 27.sp)
                    }
                    Spacer(Modifier.width(10.dp))
                    Box(Modifier.size(42.dp).background(lavender, androidx.compose.foundation.shape.CircleShape), contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text(active!!.title.firstOrNull()?.toString() ?: "م", color = purple, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                    }
                    Spacer(Modifier.width(10.dp))
                    Column(Modifier.weight(1f)) {
                        Text(active!!.title.ifBlank { "گفتگوی خصوصی" }, color = ink, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                        Text("گفتگوی خصوصی", color = muted, fontSize = 11.sp)
                    }
                    Text("⋮", color = purple, fontSize = 23.sp, modifier = Modifier.clickable { showReportDialog = true }.padding(8.dp))
                }
                Spacer(Modifier.height(10.dp))
                Column(Modifier.weight(1f).fillMaxWidth().background(Color.White, RoundedCornerShape(20.dp))
                    .border(1.dp, line, RoundedCornerShape(20.dp)).padding(10.dp).verticalScroll(rememberScrollState())) {
                    if (messages.isEmpty() && !busy) {
                        Text("گفتگو را با ارسال اولین پیام شروع کنید.", color = muted, fontSize = 12.sp,
                            modifier = Modifier.align(androidx.compose.ui.Alignment.CenterHorizontally).padding(20.dp))
                    }
                    messages.forEach { message ->
                        val mine = message.senderUid == session.uid
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = if (mine) Arrangement.Start else Arrangement.End) {
                            Column(Modifier.widthIn(max = 290.dp).padding(vertical = 4.dp)
                                .background(if (mine) purple else lavender,
                                    RoundedCornerShape(18.dp, 18.dp, if (mine) 5.dp else 18.dp, if (mine) 18.dp else 5.dp))
                                .padding(horizontal = 13.dp, vertical = 10.dp)) {
                                Text(message.text, color = if (mine) Color.White else ink, fontSize = 14.sp)
                            }
                        }
                    }
                }
                Spacer(Modifier.height(9.dp))
                Row(Modifier.fillMaxWidth().background(Color.White, RoundedCornerShape(24.dp))
                    .border(1.dp, line, RoundedCornerShape(24.dp)).padding(horizontal = 8.dp, vertical = 5.dp),
                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    BasicTextField(draft, { if (it.length <= 4000) draft = it },
                        Modifier.weight(1f).padding(horizontal = 10.dp, vertical = 10.dp),
                        textStyle = TextStyle(color = ink, fontSize = 14.sp), cursorBrush = SolidColor(purple),
                        decorationBox = { inner ->
                            if (draft.isEmpty()) Text("پیام خود را بنویسید...", color = muted, fontSize = 13.sp)
                            inner()
                        })
                    Box(Modifier.size(40.dp).background(purple, androidx.compose.foundation.shape.CircleShape).clickable {
                        val selected = active
                        val outgoing = draft.trim()
                        if (selected != null && outgoing.isNotEmpty() && !busy) {
                            busy = true
                            error = ""
                            draft = ""
                            scope.launch {
                                try {
                                    withContext(Dispatchers.IO) { sendChat(session, selected, outgoing) }
                                    messages = withContext(Dispatchers.IO) { fetchChatMessages(session, selected.id) }
                                    conversations = withContext(Dispatchers.IO) { fetchChatConversations(session) }
                                } catch (e: Exception) {
                                    draft = outgoing
                                    error = e.message ?: "ارسال پیام ناموفق بود."
                                }
                                busy = false
                            }
                        }
                    }, contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text("➤", color = Color.White, fontSize = 19.sp)
                    }
                }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    Text("گزارش گفتگو", color = muted, fontSize = 11.sp, modifier = Modifier.clickable { showReportDialog = true }.padding(6.dp))
                }
            }
            if (busy) LinearProgressIndicator(Modifier.fillMaxWidth().padding(top = 7.dp), color = purple)
            if (error.isNotBlank()) Text(error.take(240), color = Color(0xFFB3264A), fontSize = 11.sp, modifier = Modifier.padding(top = 5.dp))
        }
    }
    if (showReportDialog) {
        val targetUid = active?.memberIds?.firstOrNull { it != session.uid }.orEmpty()
        AlertDialog(
            onDismissRequest = { if (!reportBusy) showReportDialog = false },
            containerColor = Color.White,
            title = { Text("گزارش تخلف کاربر", color = ink, fontWeight = FontWeight.Bold) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("نوع تخلف را انتخاب کنید", color = purple)
                    listOf("abuse" to "توهین و آزار", "cheating" to "تقلب", "harassment" to "مزاحمت", "privacy" to "نقض حریم خصوصی", "other" to "سایر").forEach { (value, label) ->
                        Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically, modifier = Modifier.fillMaxWidth().clickable { reportCategory = value }) {
                            RadioButton(selected = reportCategory == value, onClick = { reportCategory = value })
                            Text(label, color = ink, fontSize = 13.sp)
                        }
                    }
                    OutlinedTextField(value = reportDetails, onValueChange = { if (it.length <= 1000) reportDetails = it },
                        label = { Text("شرح تخلف") }, minLines = 3, maxLines = 5,
                        colors = OutlinedTextFieldDefaults.colors(focusedTextColor = ink, unfocusedTextColor = ink, focusedBorderColor = purple, unfocusedBorderColor = line))
                    if (reportStatus.isNotBlank()) Text(reportStatus, color = purple, fontSize = 12.sp)
                }
            },
            confirmButton = {
                TextButton(enabled = !reportBusy && reportDetails.trim().length >= 8 && targetUid.isNotBlank(), onClick = {
                    reportBusy = true
                    reportStatus = "در حال ثبت گزارش..."
                    scope.launch {
                        try {
                            withContext(Dispatchers.IO) { submitViolationReport(session, targetUid, reportCategory, reportDetails.trim(), "پیام‌رسان") }
                            reportDetails = ""
                            reportBusy = false
                            showReportDialog = false
                            error = "گزارش شما با موفقیت ثبت شد."
                        } catch (e: Exception) {
                            reportStatus = e.message ?: "ثبت گزارش ناموفق بود."
                            reportBusy = false
                        }
                    }
                }) { Text("ارسال گزارش", color = purple) }
            },
            dismissButton = { TextButton(enabled = !reportBusy, onClick = { showReportDialog = false }) { Text("انصراف", color = ink) } }
        )
    }
}
private data class StoreProduct(
    val id: String, val name: String, val description: String,
    val category: String, val icon: String, val priceCoins: Int, val imageUrl: String
)

private data class StorePurchase(
    val productName: String, val priceCoins: Int, val createdAt: String, val status: String
)

private fun storeHttp(session: LoginSession, path: String, method: String = "GET"): JSONObject {
    val connection = (URL("https://mafia-online-ai.erfanforozanfar.workers.dev" + path).openConnection() as HttpURLConnection).apply {
        requestMethod = method
        connectTimeout = 20000
        readTimeout = 20000
        setRequestProperty("Authorization", "Bearer ${session.idToken}")
        setRequestProperty("Content-Type", "application/json")
    }
    return try {
        val stream = if (connection.responseCode in 200..299) connection.inputStream else connection.errorStream
        val text = stream?.bufferedReader()?.use { it.readText() } ?: "{}"
        val result = if (text.isBlank()) JSONObject() else JSONObject(text)
        if (connection.responseCode !in 200..299) throw IllegalStateException(result.optString("error", "درخواست فروشگاه ناموفق بود."))
        result
    } finally { connection.disconnect() }
}

private fun fetchStoreBalance(session: LoginSession): Int {
    val result = storeHttp(session, "/store/balance")
    return result.optInt("coins", 0)
}

@Composable
fun ShopPage(session: LoginSession, context: android.content.Context) {
    var products by remember(session.uid) { mutableStateOf<List<StoreProduct>>(emptyList()) }
    var purchases by remember(session.uid) { mutableStateOf<List<StorePurchase>>(emptyList()) }
    var ownedProductIds by remember(session.uid) { mutableStateOf<Set<String>>(emptySet()) }
    var confirmProduct by remember { mutableStateOf<StoreProduct?>(null) }
    var balance by remember(session.uid) { mutableIntStateOf(0) }
    var loading by remember { mutableStateOf(false) }
    var buyingId by remember { mutableStateOf("") }
    var message by remember { mutableStateOf("") }
    val scope = rememberCoroutineScope()
    val prefs = remember(session.phone) {
        context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
    }

    fun refreshStore() {
        if (loading) return
        loading = true
        message = ""
        scope.launch {
            try {
                val data = withContext(Dispatchers.IO) {
                    val catalog = storeHttp(session, "/store/catalog")
                    val history = storeHttp(session, "/store/my-purchases")
                    val coins = fetchStoreBalance(session)
                    Triple(catalog, history, coins)
                }
                val array = data.first.optJSONArray("products") ?: org.json.JSONArray()
                val ownedArray = data.first.optJSONArray("ownedProductIds") ?: org.json.JSONArray()
                ownedProductIds = (0 until ownedArray.length()).mapNotNull { ownedArray.optString(it).takeIf { id -> id.isNotBlank() } }.toSet()
                products = (0 until array.length()).mapNotNull { index ->
                    val p = array.optJSONObject(index) ?: return@mapNotNull null
                    StoreProduct(p.optString("id"), p.optString("name"), p.optString("description"),
                        p.optString("category", "other"), p.optString("icon", "🎁"), p.optInt("priceCoins"), p.optString("imageUrl"))
                }
                val historyArray = data.second.optJSONArray("purchases") ?: org.json.JSONArray()
                purchases = (0 until historyArray.length()).mapNotNull { index ->
                    val p = historyArray.optJSONObject(index) ?: return@mapNotNull null
                    StorePurchase(p.optString("productName"), p.optInt("priceCoins"), p.optString("createdAt"), p.optString("status"))
                }
                balance = data.third
                prefs.edit().putInt("coins_" + session.phone, balance).apply()
            } catch (e: Exception) {
                message = e.message ?: "دریافت فروشگاه ناموفق بود."
            }
            loading = false
        }
    }

    fun buyProduct(product: StoreProduct) {
        if (buyingId.isNotBlank()) return
        buyingId = product.id
        message = ""
        scope.launch {
            try {
                val result = withContext(Dispatchers.IO) {
                    storeHttp(session, "/store/purchase/" + java.net.URLEncoder.encode(product.id, "UTF-8"), "POST")
                }
                balance = result.optInt("coins", balance - product.priceCoins)
                ownedProductIds = ownedProductIds + product.id
                prefs.edit().putInt("coins_" + session.phone, balance).apply()
                refreshStore()
                message = "خرید «${product.name}» با موفقیت انجام شد و به دارایی‌ها اضافه شد."
            } catch (e: Exception) {
                message = e.message ?: "خرید انجام نشد."
            }
            buyingId = ""
        }
    }

    LaunchedEffect(session.uid) { refreshStore() }

    confirmProduct?.let { product ->
        AlertDialog(
            onDismissRequest = { confirmProduct = null },
            title = { Text("تأیید خرید", color = Color(0xFF302442)) },
            text = { Text("محصول «${product.name}» با ${product.priceCoins} سکه خریداری شود؟", color = Color(0xFF625873)) },
            confirmButton = {
                TextButton(onClick = { confirmProduct = null; buyProduct(product) }) {
                    Text("تأیید خرید", color = Purple)
                }
            },
            dismissButton = {
                TextButton(onClick = { confirmProduct = null }) { Text("انصراف", color = Color(0xFF302442)) }
            },
            containerColor = Color(0xFFFFFFFF)
        )
    }

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 10.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Header("فروشگاه")
        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(20.dp),
            colors = CardDefaults.cardColors(containerColor = SurfaceDark)) {
            Row(modifier = Modifier.fillMaxWidth().padding(16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Column {
                    Text("موجودی کیف پول", color = Color(0xFF625873), fontSize = 12.sp)
                    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) { CoinMark(30.dp); Text("$balance سکه", color = Gold, fontSize = 23.sp, fontWeight = FontWeight.Bold) }
                }
                Text("🪙", fontSize = 30.sp)
            }
        }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Text("محصولات فروشگاه", color = Color(0xFF302442), fontWeight = FontWeight.Bold, fontSize = 17.sp)
            Text("⟳ بروزرسانی", color = Neon, modifier = Modifier.clickable { refreshStore() }.padding(8.dp))
        }
        if (loading && products.isEmpty()) LinearProgressIndicator(Modifier.fillMaxWidth(), color = Neon)
        else if (products.isEmpty()) Text("فعلاً محصول فعالی در فروشگاه وجود ندارد.", color = Color(0xFF625873), fontSize = 13.sp)
        products.forEach { product ->
            Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(18.dp),
                colors = CardDefaults.cardColors(containerColor = SurfaceDark)) {
                Row(Modifier.fillMaxWidth().padding(14.dp), horizontalArrangement = Arrangement.spacedBy(12.dp),
                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                    Text(product.icon, fontSize = 32.sp)
                    Column(Modifier.weight(1f)) {
                        Text(product.name, color = Color(0xFF302442), fontWeight = FontWeight.Bold, fontSize = 15.sp)
                        if (product.description.isNotBlank()) Text(product.description, color = Color(0xFF625873), fontSize = 12.sp)
                        Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) { CoinMark(18.dp); Text("${product.priceCoins} سکه", color = Gold, fontWeight = FontWeight.Bold, fontSize = 13.sp) }
                    }
                    MafiaAnimatedButton(onClick = { confirmProduct = product },
                        enabled = buyingId.isBlank() && !loading && product.id !in ownedProductIds,
                        colors = ButtonDefaults.buttonColors(containerColor = Purple, contentColor = Color.White),
                        shape = RoundedCornerShape(12.dp)) {
                        Text(when {
                            buyingId == product.id -> "..."
                            product.id in ownedProductIds -> "خریداری شد"
                            else -> "خرید"
                        })
                    }
                }
            }
        }
        if (message.isNotBlank()) Text(message,
            color = if (message.contains("موفقیت")) Color(0xFF82D9A2) else Color(0xFFFF8B9B), fontSize = 12.sp)
        Text("سوابق خرید من", color = Color(0xFF302442), fontWeight = FontWeight.Bold, fontSize = 17.sp)
        if (purchases.isEmpty()) Text("هنوز خریدی ثبت نشده است.", color = Color(0xFF625873), fontSize = 12.sp)
        else purchases.take(20).forEach { purchase ->
            Row(Modifier.fillMaxWidth().background(SurfaceDark, RoundedCornerShape(12.dp)).padding(12.dp),
                horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text(purchase.productName, color = Color(0xFF302442), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    Text(purchase.createdAt.take(10), color = Color(0xFF8B8497), fontSize = 10.sp)
                }
                Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) { CoinMark(16.dp); Text("${purchase.priceCoins} سکه", color = Gold, fontSize = 12.sp) }
            }
        }
    }
}

@Composable
fun ProfilePage(session: LoginSession, context: android.content.Context, onSettings: () -> Unit = {}, onLogout: () -> Unit) {
    val phone = session.phone
    val prefs = remember(phone) {
        context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
    }
    var firstName by remember(phone) { mutableStateOf(prefs.getString("firstName_$phone", "") ?: "") }
    var lastName by remember(phone) { mutableStateOf(prefs.getString("lastName_$phone", "") ?: "") }
    var nickname by remember(phone) { mutableStateOf(prefs.getString("nickname_$phone", "") ?: "") }
    var bio by remember(phone) { mutableStateOf(prefs.getString("bio_$phone", "") ?: "") }
    var favoriteRole by remember(phone) { mutableStateOf(prefs.getString("favoriteRole_$phone", "فرقی ندارد") ?: "فرقی ندارد") }
    var memberSince by remember(phone) { mutableStateOf(prefs.getString("memberSince_$phone", "") ?: "") }
    var accountStatus by remember(phone) { mutableStateOf(prefs.getString("accountStatus_$phone", "فعال") ?: "فعال") }
    var birthDate by remember(phone) { mutableStateOf(prefs.getString("birthDate_$phone", "") ?: "") }
    var editProfile by remember { mutableStateOf(false) }
    var selectedProfileTab by remember { mutableStateOf("درباره من") }
    var roleMenuExpanded by remember { mutableStateOf(false) }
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
        withContext(Dispatchers.IO) { try { syncCloudProfileToLocal(session, context) } catch (_: Exception) { } }
        bio = prefs.getString("bio_$phone", "") ?: ""
        favoriteRole = prefs.getString("favoriteRole_$phone", "فرقی ندارد") ?: "فرقی ندارد"
        memberSince = prefs.getString("memberSince_$phone", "") ?: ""
        accountStatus = prefs.getString("accountStatus_$phone", "فعال") ?: "فعال"
    }
    var walletBalance by remember(session.uid) { mutableIntStateOf(prefs.getInt("coins_$phone", 0)) }
    var walletLoading by remember { mutableStateOf(false) }
    var walletError by remember { mutableStateOf("") }
    fun refreshWallet() {
        if (walletLoading) return
        walletLoading = true
        walletError = ""
        Thread {
            try {
                val latestBalance = fetchStoreBalance(session)
                prefs.edit().putInt("coins_$phone", latestBalance).apply()
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    walletBalance = latestBalance
                    walletLoading = false
                }
            } catch (e: Exception) {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    walletLoading = false
                    walletError = e.message ?: "دریافت موجودی کیف پول ناموفق بود."
                }
            }
        }.start()
    }
    LaunchedEffect(session.uid) {
        refreshWallet()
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

    var gender by remember(phone) { mutableStateOf(prefs.getString("gender_$phone", "") ?: "") }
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
    val ownInviteCode = prefs.getString("inviteCode_$phone", "—") ?: "—"
    val displayName = nickname.ifBlank { firstName.ifBlank { "بازیکن مافیا" } }
    val joinedLabel = memberSince.take(10).replace('-', '/').ifBlank { "نامشخص" }
    val maskedPhone = if (phone.length > 7) phone.take(4) + " *** " + phone.takeLast(4) else "ثبت‌شده و محرمانه"

    if (editProfile) {
        Column(
            modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 10.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                Text("ویرایش پروفایل", color = Color(0xFF302442), fontSize = 23.sp, fontWeight = FontWeight.Bold,
                    modifier = Modifier.weight(1f), textAlign = TextAlign.Center)
                Surface(
                    modifier = Modifier.size(44.dp).clickable(enabled = !savingProfile) { editProfile = false },
                    shape = androidx.compose.foundation.shape.CircleShape, color = SurfaceDark,
                    border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = .55f))
                ) { Box(contentAlignment = androidx.compose.ui.Alignment.Center) { Text("‹", color = Gold, fontSize = 30.sp) } }
            }
            Box(Modifier.fillMaxWidth(), contentAlignment = androidx.compose.ui.Alignment.Center) {
                Box(Modifier.size(132.dp), contentAlignment = androidx.compose.ui.Alignment.Center) {
                    Box(Modifier.fillMaxSize().border(3.dp, Color(0xFF8B5CF6), androidx.compose.foundation.shape.CircleShape).padding(6.dp)
                        .clip(androidx.compose.foundation.shape.CircleShape).background(Color(0xFFF0EAFE)),
                        contentAlignment = androidx.compose.ui.Alignment.Center) {
                        if (shownAvatar != null) Image(shownAvatar, contentDescription = "آواتار پروفایل",
                            modifier = Modifier.fillMaxSize().clip(androidx.compose.foundation.shape.CircleShape),
                            contentScale = ContentScale.Crop)
                        else Text("♟", color = Color(0xFF7C3AED), fontSize = 48.sp)
                    }
                    Surface(Modifier.align(androidx.compose.ui.Alignment.BottomEnd).offset(x = 2.dp, y = 2.dp)
                        .size(42.dp).clickable(enabled = !uploadingPhoto) { photoPicker.launch(arrayOf("image/*")) },
                        shape = androidx.compose.foundation.shape.CircleShape, color = Color(0xFF7C3AED),
                        border = androidx.compose.foundation.BorderStroke(3.dp, Color.White), shadowElevation = 4.dp) {
                        Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                            if (uploadingPhoto) CircularProgressIndicator(Modifier.size(19.dp), color = Color.White, strokeWidth = 2.dp)
                            else Text("📷", fontSize = 18.sp)
                        }
                    }
                }
            }
            Text("برای تغییر عکس، دکمه دوربین را لمس کن.", color = Color(0xFF625873),
                fontSize = 11.sp, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.Center)
            Text("شناسه کاربری: ${session.uid.take(12).uppercase()}", color = Color(0xFF302442).copy(alpha = .65f),
                modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.End, fontSize = 12.sp)
            ProfileEditField("نام نمایشی", nickname, { nickname = it }, "نام مستعار")
            ProfileEditField("نام", firstName, { firstName = it }, "نام")
            ProfileEditField("نام خانوادگی", lastName, { lastName = it }, "نام خانوادگی")
            ProfileEditField("سال تولد", birthDate, { birthDate = it }, "مثلاً ۱۳۸۵")
            Text("جنسیت", color = Gold, fontWeight = FontWeight.Bold, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.End)
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                listOf("زن", "مرد").forEach { option ->
                    val selected = gender == option
                    Surface(
                        modifier = Modifier.weight(1f).height(52.dp).clickable { gender = option },
                        color = if (selected) Purple else Color(0xFFFFFFFF),
                        shape = RoundedCornerShape(12.dp),
                        border = androidx.compose.foundation.BorderStroke(1.dp, if (selected) Neon else Color(0xFF302442).copy(alpha = .24f))
                    ) { Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text(option, color = if (selected) Color(0xFF302442) else Color(0xFF302442).copy(alpha = .7f), fontWeight = FontWeight.Bold)
                    } }
                }
            }
            ProfileEditField("بیوگرافی", bio, { bio = MafiaUserProfileEngine.sanitizeBio(it) }, "معرفی کوتاه (حداکثر ۱۲۰ نویسه)")
            Text("${bio.length}/120", color = Color(0xFF302442).copy(alpha = .5f), fontSize = 10.sp, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.End)
            Box {
                OutlinedButton(onClick = { roleMenuExpanded = true }, modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.outlinedButtonColors(contentColor = Neon)) {
                    Text("نقش موردعلاقه: $favoriteRole")
                }
                DropdownMenu(expanded = roleMenuExpanded, onDismissRequest = { roleMenuExpanded = false }) {
                    MafiaUserProfileEngine.favoriteRoles.forEach { role ->
                        DropdownMenuItem(text = { Text(role) }, onClick = { favoriteRole = role; roleMenuExpanded = false })
                    }
                }
            }
            Text("شماره موبایل", color = Gold, fontWeight = FontWeight.Bold, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.End)
            Surface(Modifier.fillMaxWidth(), color = SurfaceDark, shape = RoundedCornerShape(14.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = .35f))) {
                Text(maskedPhone, color = Color(0xFF302442).copy(alpha = .65f), modifier = Modifier.padding(17.dp), textAlign = TextAlign.End)
            }
            MafiaAnimatedButton(
                enabled = !savingProfile && firstName.isNotBlank() && lastName.isNotBlank() && nickname.isNotBlank(),
                onClick = {
                    savingProfile = true
                    profileMessage = "در حال ذخیره اطلاعات..."
                    Thread {
                        try {
                            saveCloudProfile(
                                session, firstName.trim(), lastName.trim(), nickname.trim(), birthDate.trim(),
                                prefs.getString("email_$phone", "") ?: "",
                                prefs.getString("inviteCode_$phone", "") ?: "",
                                avatarUrl ?: "", registerInviteCode = false
                            )
                            val safeBio = MafiaUserProfileEngine.sanitizeBio(bio)
                            val privateProfileFields = JSONObject()
                                .put("bio", firestoreString(safeBio))
                                .put("favoriteRole", firestoreString(favoriteRole))
                                .put("gender", firestoreString(gender))
                            val publicProfileFields = JSONObject()
                                .put("bio", firestoreString(safeBio))
                                .put("favoriteRole", firestoreString(favoriteRole))
                            firestoreCall("PATCH", "users/${session.uid}", session.idToken, JSONObject().put("fields", privateProfileFields))
                            firestoreCall("PATCH", "publicProfiles/${session.uid}", session.idToken, JSONObject().put("fields", publicProfileFields))
                            prefs.edit().putString("bio_$phone", safeBio).putString("favoriteRole_$phone", favoriteRole)
                                .putString("gender_$phone", gender).putString("firstName_$phone", firstName.trim())
                                .putString("lastName_$phone", lastName.trim()).putString("nickname_$phone", nickname.trim())
                                .putString("birthDate_$phone", birthDate.trim()).apply()
                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                savingProfile = false; profileMessage = "اطلاعات با موفقیت ذخیره شد."; editProfile = false
                            }
                        } catch (e: Exception) {
                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                savingProfile = false; profileMessage = e.message ?: "ذخیره اطلاعات ناموفق بود."
                            }
                        }
                    }.start()
                },
                modifier = Modifier.fillMaxWidth(),
                colors = ButtonDefaults.buttonColors(containerColor = Purple),
                shape = RoundedCornerShape(15.dp)
            ) { Text(if (savingProfile) "در حال ذخیره..." else "ذخیره", color = Color(0xFF302442), fontSize = 18.sp) }
            if (profileMessage.isNotBlank()) Text(profileMessage, color = Neon, fontSize = 12.sp)
        }
    } else {
        val profileText = Color(0xFF282431)
        val profileMuted = Color(0xFF6B6475)
        val profileCanvas = Color(0xFFF7F5FC)
        val profileCard = Color.White
        Column(
            modifier = Modifier.fillMaxSize().background(profileCanvas),
            verticalArrangement = Arrangement.spacedBy(0.dp)
        ) {
            Row(
                Modifier.fillMaxWidth().background(Color.White).padding(horizontal = 14.dp, vertical = 9.dp),
                verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
            ) {
                Surface(Modifier.size(36.dp).clickable { onSettings() },
                    shape = androidx.compose.foundation.shape.CircleShape, color = Color(0xFFF0EAFE)) {
                    Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text("⚙", color = Color(0xFF6D28D9), fontSize = 19.sp)
                    }
                }
                Spacer(Modifier.weight(1f))
                Text("پروفایل", color = profileText, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold)
                Spacer(Modifier.weight(1f))
                Surface(Modifier.size(36.dp).clickable { editProfile = true },
                    shape = androidx.compose.foundation.shape.CircleShape, color = Color(0xFFF0EAFE)) {
                    Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Text("✎", color = Color(0xFF6D28D9), fontSize = 18.sp)
                    }
                }
            }
            Box(Modifier.fillMaxWidth().height(88.dp)) {
                Box(Modifier.fillMaxSize().background(
                    brush = androidx.compose.ui.graphics.Brush.horizontalGradient(
                        listOf(Color(0xFFF0EAFE), Color(0xFF493064), Color(0xFFF0EAFE))
                    )
                ))
                Text("♠   ♥     ♦      ♣", color = Color.White.copy(alpha = .18f), fontSize = 23.sp,
                    modifier = Modifier.align(androidx.compose.ui.Alignment.Center))
                Surface(Modifier.align(androidx.compose.ui.Alignment.TopStart).padding(8.dp),
                    color = Color(0xFF655A78), shape = RoundedCornerShape(16.dp)) {
                    Text("♛ بازیکن عادی", color = Color.White, fontSize = 10.sp, modifier = Modifier.padding(horizontal = 9.dp, vertical = 5.dp))
                }
            }
            Column(
                Modifier.fillMaxWidth().background(Color.White).padding(horizontal = 12.dp),
                horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally
            ) {
                Box(Modifier.fillMaxWidth().height(48.dp), contentAlignment = androidx.compose.ui.Alignment.TopCenter) {
                    Box(Modifier.offset(y = (-42).dp).size(96.dp), contentAlignment = androidx.compose.ui.Alignment.Center) {
                        Surface(
                            modifier = Modifier.size(88.dp).clickable { photoPicker.launch(arrayOf("image/*")) },
                            shape = androidx.compose.foundation.shape.CircleShape, color = Color.White,
                            border = androidx.compose.foundation.BorderStroke(4.dp, Color.White), shadowElevation = 3.dp
                        ) {
                            Box(Modifier.padding(3.dp).clip(androidx.compose.foundation.shape.CircleShape).background(Color(0xFFEAE7EE)),
                                contentAlignment = androidx.compose.ui.Alignment.Center) {
                                if (shownAvatar != null) Image(shownAvatar, contentDescription = "تصویر پروفایل",
                                    modifier = Modifier.fillMaxSize().clip(androidx.compose.foundation.shape.CircleShape), contentScale = ContentScale.Crop)
                                else Text("♟", color = Color(0xFF7C3AED), fontSize = 38.sp)
                            }
                        }
                        Surface(
                            Modifier.align(androidx.compose.ui.Alignment.BottomEnd).size(30.dp)
                                .clickable { photoPicker.launch(arrayOf("image/*")) },
                            shape = androidx.compose.foundation.shape.CircleShape, color = Color(0xFF7C3AED),
                            border = androidx.compose.foundation.BorderStroke(2.dp, Color.White), shadowElevation = 3.dp
                        ) {
                            Box(contentAlignment = androidx.compose.ui.Alignment.Center) { Text("📷", fontSize = 14.sp) }
                        }
                    }
                }

                Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                    Text(displayName, color = profileText, fontSize = 19.sp, fontWeight = FontWeight.ExtraBold)
                    Surface(color = Color(0xFFE5F9E9), shape = RoundedCornerShape(7.dp)) {
                        Text("☺ امتیاز", color = Color(0xFF2E9D50), fontSize = 10.sp, modifier = Modifier.padding(horizontal = 7.dp, vertical = 4.dp))
                    }
                }
                Text("@${session.uid.take(10).uppercase()}", color = Color(0xFF5B21B6), fontSize = 11.sp)
                Row(Modifier.fillMaxWidth().padding(top = 8.dp, bottom = 8.dp), horizontalArrangement = Arrangement.SpaceEvenly) {
                    Column(horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                        Text("—", color = profileText, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                        Text("دنبال می‌کنم", color = profileMuted, fontSize = 10.sp)
                    }
                    Column(horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                        Text("—", color = profileText, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                        Text("دنبال‌کننده", color = profileMuted, fontSize = 10.sp)
                    }
                    Column(horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                        Text(if (walletLoading) "…" else walletBalance.toString(), color = profileText, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                        Text("سکه", color = profileMuted, fontSize = 10.sp)
                    }
                }
            }
            Row(Modifier.fillMaxWidth().background(Color.White).padding(horizontal = 10.dp), horizontalArrangement = Arrangement.SpaceEvenly) {
                listOf("درباره من", "دستاوردها").forEach { tab ->
                    Column(Modifier.weight(1f).clickable { selectedProfileTab = tab }.padding(top = 8.dp),
                        horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                        Text(tab, color = if (selectedProfileTab == tab) profileText else profileMuted,
                            fontSize = 12.sp, fontWeight = if (selectedProfileTab == tab) FontWeight.Bold else FontWeight.Normal)
                        Spacer(Modifier.height(6.dp))
                        Box(Modifier.width(54.dp).height(2.dp).clip(RoundedCornerShape(3.dp))
                            .background(if (selectedProfileTab == tab) Color(0xFF393342) else Color.Transparent))
                    }
                }
            }
            Column(Modifier.fillMaxWidth().weight(1f).padding(horizontal = 10.dp, vertical = 8.dp),
                verticalArrangement = Arrangement.spacedBy(6.dp)) {
                if (selectedProfileTab == "درباره من") {
                    Surface(Modifier.fillMaxWidth().weight(1f), color = profileCard, shape = RoundedCornerShape(14.dp)) {
                        Column(Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 8.dp),
                            verticalArrangement = Arrangement.SpaceEvenly) {
                            Text("درباره من", color = profileText, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                            Text(bio.ifBlank { "هنوز بیوگرافی‌ای ثبت نکرده‌ای..." }, color = profileMuted, fontSize = 10.sp, maxLines = 2)
                            Divider(color = Color(0xFFE8E6EB))
                            ProfileInfoRow("شناسه کاربری", session.uid.take(14).uppercase())
                            ProfileInfoRow("شماره موبایل", maskedPhone)
                            ProfileInfoRow("عضویت", joinedLabel)
                            ProfileInfoRow("کد معرف", ownInviteCode)
                            ProfileInfoRow("نقش موردعلاقه", favoriteRole)
                            ProfileInfoRow("وضعیت حساب", accountStatus)
                        }
                    }
                } else {
                    Surface(Modifier.fillMaxWidth().weight(1f), color = profileCard, shape = RoundedCornerShape(14.dp)) {
                        Column(Modifier.fillMaxWidth().padding(12.dp), horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Center) {
                            Text("🏆", fontSize = 30.sp)
                            Text("دستاوردهای من", color = profileText, fontSize = 14.sp, fontWeight = FontWeight.Bold)
                            Text("با ثبت نتایج واقعی بازی‌ها، دستاوردهایت اینجا نمایش داده می‌شوند.",
                                color = profileMuted, fontSize = 10.sp, textAlign = TextAlign.Center)
                        }
                    }
                }
                if (profileMessage.isNotBlank()) Text(profileMessage, color = Purple, fontSize = 10.sp)
                if (walletError.isNotBlank()) Text(walletError, color = Color(0xFF9B3434), fontSize = 9.sp)
            }
        }
    }

}


@Composable
private fun ProfileEditField(label: String, value: String, onValueChange: (String) -> Unit, placeholder: String) {
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Text(label, color = Gold, fontWeight = FontWeight.Bold, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.End)
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier.fillMaxWidth(),
            placeholder = { Text(placeholder, color = White.copy(alpha = .35f)) },
            singleLine = label != "بیوگرافی",
            minLines = if (label == "بیوگرافی") 2 else 1,
            colors = OutlinedTextFieldDefaults.colors(
                focusedTextColor = White,
                unfocusedTextColor = White,
                focusedBorderColor = Neon,
                unfocusedBorderColor = White.copy(alpha = .35f),
                focusedLabelColor = Neon,
                unfocusedLabelColor = White.copy(alpha = .55f),
                cursorColor = Neon
            ),
            shape = RoundedCornerShape(14.dp)
        )
    }
}

@Composable
private fun ProfileSummaryCard(
    title: String,
    value: String,
    icon: String,
    loading: Boolean,
    error: String,
    onClick: () -> Unit
) {
    Surface(
        modifier = Modifier.fillMaxWidth().clickable(onClick = onClick),
        color = Color(0xFFFFFFFF),
        shape = RoundedCornerShape(19.dp),
        border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = .28f))
    ) {
        Row(Modifier.fillMaxWidth().padding(17.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Surface(shape = androidx.compose.foundation.shape.CircleShape, color = Purple.copy(alpha = .18f)) {
                Box(Modifier.size(54.dp), contentAlignment = androidx.compose.ui.Alignment.Center) {
                    Text(icon, color = Neon, fontSize = 25.sp)
                }
            }
            Column(Modifier.weight(1f).padding(horizontal = 12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(title, color = White, fontWeight = FontWeight.Bold, fontSize = 16.sp)
                Text(if (loading) "در حال بروزرسانی..." else value, color = Neon, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                if (error.isNotBlank()) Text(error, color = Color(0xFFFF8B9B), fontSize = 10.sp)
            }
            Text("‹", color = Gold, fontSize = 27.sp)
        }
    }
}

@Composable
private fun ProfileInfoRow(label: String, value: String) {
    Row(
        Modifier.fillMaxWidth().padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
    ) {
        Text(value, color = Color(0xFF37323D), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
        Text(label, color = Color(0xFF6B6475), fontSize = 13.sp)
    }
}


private data class UserPrivacySettings(
    val galleryPublic: Boolean = true,
    val allowDirectMessages: Boolean = true,
    val showOnlineStatus: Boolean = true,
    val gameNotifications: Boolean = true
)

private fun loadUserPrivacySettings(session: LoginSession): UserPrivacySettings {
    val doc = try {
        firestoreCall("GET", "userSettings/${session.uid}", session.idToken)
    } catch (_: Exception) {
        val defaults = UserPrivacySettings()
        saveUserPrivacySettings(session, defaults)
        return defaults
    }
    val fields = doc.optJSONObject("fields") ?: JSONObject()
    fun bool(key: String, fallback: Boolean) = fields.optJSONObject(key)?.optBoolean("booleanValue", fallback) ?: fallback
    return UserPrivacySettings(
        galleryPublic = bool("galleryPublic", true),
        allowDirectMessages = bool("allowDirectMessages", true),
        showOnlineStatus = bool("showOnlineStatus", true),
        gameNotifications = bool("gameNotifications", true)
    )
}

private fun saveUserPrivacySettings(session: LoginSession, value: UserPrivacySettings) {
    val fields = JSONObject()
        .put("galleryPublic", JSONObject().put("booleanValue", value.galleryPublic))
        .put("allowDirectMessages", JSONObject().put("booleanValue", value.allowDirectMessages))
        .put("showOnlineStatus", JSONObject().put("booleanValue", value.showOnlineStatus))
        .put("gameNotifications", JSONObject().put("booleanValue", value.gameNotifications))
        .put("updatedAt", JSONObject().put("timestampValue", java.time.Instant.now().toString()))
    firestoreCall("PATCH", "userSettings/${session.uid}", session.idToken, JSONObject().put("fields", fields))
}

@Composable
private fun UserSettingsPage(session: LoginSession, onBack: () -> Unit, onLogout: () -> Unit) {
    var privacy by remember(session.uid) { mutableStateOf(UserPrivacySettings()) }
    var loading by remember { mutableStateOf(true) }
    var saving by remember { mutableStateOf(false) }
    var message by remember { mutableStateOf("در حال دریافت تنظیمات...") }

    LaunchedEffect(session.uid) {
        withContext(Dispatchers.IO) {
            try {
                val loaded = loadUserPrivacySettings(session)
                kotlinx.coroutines.withContext(kotlinx.coroutines.Dispatchers.Main) {
                    privacy = loaded
                    loading = false
                    message = ""
                }
            } catch (e: Exception) {
                kotlinx.coroutines.withContext(kotlinx.coroutines.Dispatchers.Main) {
                    loading = false
                    message = e.message ?: "دریافت تنظیمات ناموفق بود."
                }
            }
        }
    }

    fun update(next: UserPrivacySettings) {
        if (saving || loading) return
        val previous = privacy
        privacy = next
        saving = true
        message = "در حال ذخیره تنظیمات..."
        Thread {
            try {
                saveUserPrivacySettings(session, next)
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    saving = false
                    message = "تنظیمات با موفقیت ذخیره شد."
                }
            } catch (e: Exception) {
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    privacy = previous
                    saving = false
                    message = e.message ?: "ذخیره تنظیمات ناموفق بود."
                }
            }
        }.start()
    }

    Column(
        modifier = Modifier.fillMaxSize().background(Color(0xFFF7F5FC)).padding(horizontal = 18.dp, vertical = 14.dp)
            .verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Surface(Modifier.size(42.dp).clickable { onBack() }, shape = androidx.compose.foundation.shape.CircleShape,
                color = Color(0xFFEDE5FC)) {
                Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                    Text("‹", color = Color(0xFF6D28D9), fontSize = 30.sp)
                }
            }
            Spacer(Modifier.weight(1f))
            Column(horizontalAlignment = androidx.compose.ui.Alignment.End) {
                Text("MAFIA ONLINE", color = Color(0xFF8B5CF6), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                Text("تنظیمات و حریم خصوصی", color = Color(0xFF302442), fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
            }
        }
        Text("حریم خصوصی", color = Color(0xFF6D28D9), fontSize = 18.sp, fontWeight = FontWeight.Bold)
        PrivacySettingRow(
            title = "نمایش گالری برای دیگران",
            description = "با خاموش‌کردن این گزینه، عکس‌های گالری فقط برای خودت قابل مشاهده‌اند.",
            checked = privacy.galleryPublic,
            enabled = !loading && !saving
        ) { update(privacy.copy(galleryPublic = it)) }
        PrivacySettingRow(
            title = "دریافت پیام خصوصی",
            description = "اگر خاموش باشد، کاربران دیگر نمی‌توانند گفتگوی خصوصی جدیدی با تو شروع کنند.",
            checked = privacy.allowDirectMessages,
            enabled = !loading && !saving
        ) { update(privacy.copy(allowDirectMessages = it)) }

        Spacer(Modifier.height(4.dp))
        Text("وضعیت و اعلان‌ها", color = Color(0xFF6D28D9), fontSize = 18.sp, fontWeight = FontWeight.Bold)
        PrivacySettingRow(
            title = "نمایش وضعیت آنلاین",
            description = "ذخیره ترجیح نمایش وضعیت آنلاین؛ نمایش واقعی پس از راه‌اندازی سرویس حضور فعال می‌شود.",
            checked = privacy.showOnlineStatus,
            enabled = !loading && !saving
        ) { update(privacy.copy(showOnlineStatus = it)) }
        PrivacySettingRow(
            title = "اعلان‌های بازی",
            description = "ذخیره ترجیح دریافت اعلان‌ها؛ ارسال اعلان پس از اتصال سرویس اعلان فعال می‌شود.",
            checked = privacy.gameNotifications,
            enabled = !loading && !saving
        ) { update(privacy.copy(gameNotifications = it)) }

        if (loading) CircularProgressIndicator(color = Color(0xFF7C3AED), modifier = Modifier.size(24.dp))
        if (message.isNotBlank()) Text(message, color = if (message.contains("ناموفق")) Color(0xFFB4234D) else Color(0xFF6D28D9), fontSize = 12.sp)
        OutlinedButton(onClick = onBack, modifier = Modifier.fillMaxWidth()) {
            Text("بازگشت به پروفایل", color = Color(0xFF6D28D9))
        }
        OutlinedButton(onClick = onLogout, modifier = Modifier.fillMaxWidth(),
            colors = ButtonDefaults.outlinedButtonColors(contentColor = Color(0xFFB4234D))) {
            Text("خروج از حساب")
        }
    }
}

@Composable
private fun PrivacySettingRow(
    title: String,
    description: String,
    checked: Boolean,
    enabled: Boolean,
    onCheckedChange: (Boolean) -> Unit
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(18.dp),
        color = Color.White,
        border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFFD9CCF2))
    ) {
        Row(
            modifier = Modifier.fillMaxWidth().padding(15.dp),
            verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
        ) {
            Column(Modifier.weight(1f)) {
                Text(title, color = Color(0xFF302442), fontSize = 14.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(5.dp))
                Text(description, color = Color(0xFF625873), fontSize = 11.sp)
            }
            Switch(checked = checked, onCheckedChange = onCheckedChange, enabled = enabled,
                colors = SwitchDefaults.colors(checkedThumbColor = Color.White, checkedTrackColor = Color(0xFF7C3AED), uncheckedThumbColor = Color(0xFF8B8497), uncheckedTrackColor = Color(0xFFE7E1F0)))
        }
    }
}
