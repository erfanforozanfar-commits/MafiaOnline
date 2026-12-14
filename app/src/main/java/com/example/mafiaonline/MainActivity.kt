package com.example.mafiaonline

import android.os.Bundle
import androidx.compose.animation.core.animateFloat
import android.graphics.Color as AndroidColor
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.background
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.Image
import androidx.compose.ui.graphics.asImageBitmap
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
    val bannerUrl: String = ""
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
            bannerUrl = readString(fields, "bannerUrl", "")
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

    if (session == null) {
        AuthPage(accent = accent) { result ->
            saveSession(context, result)
            session = result
        }
        return
    }

    val navigationItems = buildList {
        add("خانه")
        add("بازی")
        if (settings.showChat) add("چت")
        if (settings.showShop) add("فروشگاه")
        add("پروفایل")
    }

    if (page == "چت" && !settings.showChat) page = "خانه"
    if (page == "فروشگاه" && !settings.showShop) page = "خانه"

    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Scaffold(
            containerColor = Background,
            bottomBar = {
                NavigationBar(containerColor = SurfaceDark) {
                    navigationItems.forEach { item ->
                        NavigationBarItem(
                            selected = page == item,
                            onClick = { page = item },
                            icon = {
                                Text(
                                    when (item) {
                                        "خانه" -> "⌂"
                                        "بازی" -> "🎮"
                                        "چت" -> "💬"
                                        "فروشگاه" -> "🛍"
                                        else -> "👤"
                                    },
                                    fontSize = 20.sp
                                )
                            },
                            label = { Text(item) },
                            colors = NavigationBarItemDefaults.colors(
                                selectedIconColor = accent,
                                selectedTextColor = accent,
                                indicatorColor = accent.copy(alpha = 0.22f),
                                unselectedTextColor = White
                            )
                        )
                    }
                }
            }
        ) { padding ->
            Column(
                modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)
            ) {
                when (page) {
                    "خانه" -> HomePage(settings) { page = it }
                    "بازی" -> RoomsPage()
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
fun AuthPage(accent: Color, onAuthenticate: (LoginSession) -> Unit) {
    var phone by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var confirmPassword by remember { mutableStateOf("") }
    var createAccount by remember { mutableStateOf(true) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val context = androidx.compose.ui.platform.LocalContext.current
    var firstName by remember { mutableStateOf("") }
    var lastName by remember { mutableStateOf("") }
    var nickname by remember { mutableStateOf("") }
    var birthDate by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var inviteCode by remember { mutableStateOf("") }
    val fieldColors = OutlinedTextFieldDefaults.colors(
        focusedBorderColor = Neon, unfocusedBorderColor = Color(0xFF68428E),
        focusedLabelColor = Neon, cursorColor = Neon,
        focusedTextColor = White, unfocusedTextColor = White,
        focusedContainerColor = Color(0xB8140D20),
        unfocusedContainerColor = Color(0xA9100B19)
    )
    val glow = androidx.compose.animation.core.rememberInfiniteTransition(label = "mafiaGlow")
    val glowAlpha by glow.animateFloat(
        initialValue = 0.18f, targetValue = 0.42f,
        animationSpec = androidx.compose.animation.core.infiniteRepeatable(
            animation = androidx.compose.animation.core.tween(1800),
            repeatMode = androidx.compose.animation.core.RepeatMode.Reverse
        ), label = "glowAlpha"
    )
    CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
        Box(
            Modifier.fillMaxSize().background(
                androidx.compose.ui.graphics.Brush.verticalGradient(
                    listOf(Color(0xFF08050F), Color(0xFF1C0B31), Color(0xFF08050F))
                )
            )
        ) {
            Box(
                Modifier.align(androidx.compose.ui.Alignment.TopCenter)
                    .size(310.dp)
                    .background(
                        androidx.compose.ui.graphics.Brush.radialGradient(
                            listOf(Neon.copy(alpha = glowAlpha), Color.Transparent)
                        )
                    )
            )
            Column(
                modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState())
                    .padding(horizontal = 20.dp, vertical = 22.dp),
                horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally
            ) {
                Row(
                    Modifier.fillMaxWidth().padding(bottom = 6.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = androidx.compose.ui.Alignment.CenterVertically
                ) {
                    Text("⚙", color = Neon, fontSize = 23.sp)
                    Text("شب‌های مافیا", color = White.copy(alpha = 0.68f), fontSize = 11.sp)
                }
                Box(
                    Modifier.fillMaxWidth().padding(top = 3.dp, bottom = 10.dp),
                    contentAlignment = androidx.compose.ui.Alignment.Center
                ) {
                    Column(horizontalAlignment = androidx.compose.ui.Alignment.CenterHorizontally) {
                        Text("🌕   ♛   🌙", fontSize = 32.sp)
                        Text(
                            "MAFIA", color = Color(0xFFE9D9FF), fontSize = 39.sp,
                            fontWeight = FontWeight.Black
                        )
                        Text(
                            "ONLINE", color = Neon, fontSize = 25.sp,
                            fontWeight = FontWeight.ExtraBold
                        )
                        Text("به شهر سایه‌ها خوش آمدی", color = White.copy(alpha = 0.72f), fontSize = 12.sp)
                    }
                }
                Row(
                    Modifier.fillMaxWidth().padding(vertical = 12.dp)
                        .background(Color(0xAA130B20), RoundedCornerShape(28.dp))
                        .padding(5.dp),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    listOf(true to "ثبت نام", false to "ورود به حساب").forEach { (register, label) ->
                        Surface(
                            onClick = { createAccount = register; error = "" },
                            modifier = Modifier.weight(1f),
                            shape = RoundedCornerShape(24.dp),
                            color = if (createAccount == register) Purple else Color.Transparent,
                            border = if (createAccount == register)
                                androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.8f)) else null
                        ) {
                            Text(
                                label, modifier = Modifier.padding(vertical = 12.dp),
                                color = White, fontWeight = FontWeight.Bold,
                                textAlign = androidx.compose.ui.text.style.TextAlign.Center
                            )
                        }
                    }
                }
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(27.dp),
                    colors = CardDefaults.cardColors(containerColor = Color(0xE8171022)),
                    border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.45f))
                ) {
                    Column(
                        Modifier.fillMaxWidth().padding(17.dp),
                        verticalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        Text(
                            if (createAccount) "ساخت حساب کاربری" else "خوش برگشتی!",
                            color = White, fontSize = 21.sp, fontWeight = FontWeight.Bold
                        )
                        Text(
                            if (createAccount) "مشخصاتت را وارد کن و وارد بازی شو" else "برای ادامه، اطلاعات حسابت را وارد کن",
                            color = Neon, fontSize = 12.sp
                        )
                        if (createAccount) {
                            Box(Modifier.fillMaxWidth(), contentAlignment = androidx.compose.ui.Alignment.Center) {
                                Surface(
                                    modifier = Modifier.size(74.dp),
                                    shape = RoundedCornerShape(50),
                                    color = Color(0xFF302047),
                                    border = androidx.compose.foundation.BorderStroke(2.dp, Neon)
                                ) {
                                    Box(contentAlignment = androidx.compose.ui.Alignment.Center) {
                                        Text("👤", fontSize = 34.sp)
                                    }
                                }
                            }
                            OutlinedTextField(
                                value = nickname, onValueChange = { nickname = it },
                                modifier = Modifier.fillMaxWidth(), label = { Text("نام کاربری دلخواه") },
                                leadingIcon = { Text("♟", color = Neon) },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                            OutlinedTextField(
                                value = phone, onValueChange = { phone = it; error = "" },
                                modifier = Modifier.fillMaxWidth(), label = { Text("شماره موبایل") },
                                leadingIcon = { Text("▣", color = Neon) },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                            OutlinedTextField(
                                value = firstName, onValueChange = { firstName = it },
                                modifier = Modifier.fillMaxWidth(), label = { Text("نام") },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                            OutlinedTextField(
                                value = lastName, onValueChange = { lastName = it },
                                modifier = Modifier.fillMaxWidth(), label = { Text("نام خانوادگی") },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                            OutlinedTextField(
                                value = birthDate, onValueChange = { birthDate = it },
                                modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ تولد") },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                            OutlinedTextField(
                                value = email, onValueChange = { email = it.trim() },
                                modifier = Modifier.fillMaxWidth(), label = { Text("ایمیل") },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                            OutlinedTextField(
                                value = inviteCode, onValueChange = { inviteCode = it.uppercase().trim() },
                                modifier = Modifier.fillMaxWidth(), label = { Text("کد معرف (اختیاری)") },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                        } else {
                            OutlinedTextField(
                                value = phone, onValueChange = { phone = it; error = "" },
                                modifier = Modifier.fillMaxWidth(), label = { Text("شماره موبایل") },
                                leadingIcon = { Text("▣", color = Neon) },
                                singleLine = true, shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                        }
                        OutlinedTextField(
                            value = password, onValueChange = { password = it; error = "" },
                            modifier = Modifier.fillMaxWidth(), label = { Text("رمز عبور") },
                            leadingIcon = { Text("♙", color = Neon) },
                            singleLine = true,
                            visualTransformation = androidx.compose.ui.text.input.PasswordVisualTransformation(),
                            shape = RoundedCornerShape(24.dp), colors = fieldColors
                        )
                        if (createAccount) {
                            OutlinedTextField(
                                value = confirmPassword, onValueChange = { confirmPassword = it; error = "" },
                                modifier = Modifier.fillMaxWidth(), label = { Text("تکرار رمز عبور") },
                                leadingIcon = { Text("♙", color = Neon) },
                                singleLine = true,
                                visualTransformation = androidx.compose.ui.text.input.PasswordVisualTransformation(),
                                shape = RoundedCornerShape(24.dp), colors = fieldColors
                            )
                        }
                        if (error.isNotBlank()) Text(error, color = Color(0xFFFF8585), fontSize = 12.sp)
                        Button(
                            onClick = {
                                if (createAccount && (firstName.isBlank() || lastName.isBlank() || nickname.isBlank() || birthDate.isBlank() || email.isBlank()))
                                    error = "تکمیل نام، نام خانوادگی، نام کاربری، تاریخ تولد و ایمیل الزامی است."
                                else if (createAccount && !android.util.Patterns.EMAIL_ADDRESS.matcher(email).matches())
                                    error = "ایمیل معتبر وارد کنید."
                                else if (createAccount && password != confirmPassword)
                                    error = "تکرار رمز عبور یکسان نیست."
                                else {
                                    busy = true; error = ""
                                    Thread {
                                        try {
                                            val result = createOrLogin(phone, password, createAccount)
                                            if (createAccount) {
                                                val profilePrefs = context.getSharedPreferences("mafia_profile", android.content.Context.MODE_PRIVATE)
                                                val generatedCode = "MF" + java.util.UUID.randomUUID().toString().replace("-", "").take(8).uppercase()
                                                profilePrefs.edit().putString("firstName_" + result.phone, firstName.trim())
                                                    .putString("lastName_" + result.phone, lastName.trim())
                                                    .putString("nickname_" + result.phone, nickname.trim())
                                                    .putString("birthDate_" + result.phone, birthDate.trim())
                                                    .putString("email_" + result.phone, email.trim())
                                                    .putString("inviteCode_" + result.phone, generatedCode)
                                                    .putString("usedInvite_" + result.phone, inviteCode.trim())
                                                    .putInt("coins_" + result.phone, 0).apply()
                                                try {
                                                    saveCloudProfile(result, firstName.trim(), lastName.trim(), nickname.trim(), birthDate.trim(), email.trim(), generatedCode)
                                                    if (inviteCode.isNotBlank()) redeemReferral(result, inviteCode.trim(), context)
                                                } catch (syncError: Exception) {
                                                    profilePrefs.edit().putString("cloudSyncError_" + result.phone, syncError.message ?: "خطای همگام‌سازی").apply()
                                                }
                                            } else try { syncCloudProfileToLocal(result, context) } catch (_: Exception) { }
                                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                                busy = false; onAuthenticate(result)
                                            }
                                        } catch (e: Exception) {
                                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                                busy = false; error = e.message ?: "ارتباط برقرار نشد؛ دوباره تلاش کنید."
                                            }
                                        }
                                    }.start()
                                }
                            },
                            modifier = Modifier.fillMaxWidth().height(55.dp),
                            enabled = !busy, shape = RoundedCornerShape(28.dp),
                            colors = ButtonDefaults.buttonColors(containerColor = Purple)
                        ) {
                            if (busy) CircularProgressIndicator(modifier = Modifier.size(19.dp), color = White, strokeWidth = 2.dp)
                            else Text(if (createAccount) "♟  ثبت نام و ورود" else "ورود به حساب", fontWeight = FontWeight.Bold)
                        }
                        Text(
                            if (createAccount) "با ثبت‌نام، قوانین بازی را می‌پذیرم" else "حساب کاربری نداری؟ ثبت‌نام کن",
                            modifier = Modifier.fillMaxWidth(),
                            color = White.copy(alpha = 0.65f), fontSize = 11.sp,
                            textAlign = androidx.compose.ui.text.style.TextAlign.Center
                        )
                        if (!createAccount) {
                            TextButton(onClick = { createAccount = true; error = "" }, modifier = Modifier.fillMaxWidth()) {
                                Text("ایجاد حساب جدید", color = Neon)
                            }
                        }
                    }
                }
                Spacer(Modifier.height(18.dp))
                Text("MAFIA ONLINE  •  بازی در سایه‌ها", color = Neon.copy(alpha = 0.8f), fontSize = 11.sp)
            }
        }
    }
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
    Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState())) {
        Card(
            modifier = Modifier.fillMaxWidth().padding(bottom = 14.dp),
            shape = RoundedCornerShape(26.dp),
            colors = CardDefaults.cardColors(containerColor = Color(0xFF25113B)),
            border = androidx.compose.foundation.BorderStroke(1.dp, Neon.copy(alpha = 0.55f))
        ) {
            Column(Modifier.fillMaxWidth().padding(20.dp)) {
                Text("♛  MAFIA ONLINE", color = Gold, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(8.dp))
                Text(settings.announcement, color = White, fontSize = 21.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(7.dp))
                Text("اتاق خودت را بساز، دوستانت را دعوت کن و وارد بازی شو.", color = White.copy(alpha = 0.76f), fontSize = 13.sp)
                Spacer(Modifier.height(14.dp))
                Surface(color = Purple.copy(alpha = 0.30f), shape = RoundedCornerShape(50.dp)) {
                    Text("●  آماده‌ای برای یک بازی تازه؟", color = Neon, fontSize = 11.sp, modifier = Modifier.padding(horizontal = 12.dp, vertical = 7.dp))
                }
            }
        }
        Text("بخش‌های بازی", color = White, fontSize = 17.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(vertical = 4.dp))
        GameCard("🎮  اتاق‌های بازی", "ورود به بازی آنلاین و ساخت اتاق") { onNavigate("بازی") }
        GameCard("🎙  اتاق صوتی", "گفت‌وگو با بازیکنان")
        if (settings.showChat) GameCard("💬  دوستان و چت", "ارتباط با دوستان و پیام‌ها") { onNavigate("چت") }
        if (settings.showShop) GameCard("🛍  فروشگاه", "آواتار، استیکر و آیتم‌های بازی") { onNavigate("فروشگاه") }
        GameCard("👤  پروفایل", "مشاهده حساب و اطلاعات بازیکن") { onNavigate("پروفایل") }
    }
}

@Composable
fun RoomsPage() {
    Header("اتاق‌های مافیا")
    GameCard("اتاق کلاسیک", "ظرفیت: ۸ از ۱۰ نفر")
    GameCard("اتاق حرفه‌ای", "ظرفیت: ۶ از ۱۰ نفر")
    GameCard("اتاق دوستان", "ظرفیت: ۴ از ۸ نفر")
    GameCard("ساخت اتاق جدید", "ایجاد یک اتاق اختصاصی")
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
    Text("گالری عمومی کاربران", color = Gold, fontSize = 20.sp, fontWeight = FontWeight.Bold)
    Text("عکس‌های این بخش برای سایر کاربران واردشده قابل مشاهده است.", color = White, fontSize = 12.sp)
    Button(onClick = { galleryPicker.launch("image/*") }, enabled = !galleryBusy, modifier = Modifier.fillMaxWidth(), colors = ButtonDefaults.buttonColors(containerColor = Purple)) {
        if (galleryBusy) CircularProgressIndicator(modifier = Modifier.size(18.dp), color = White, strokeWidth = 2.dp)
        else Text("افزودن عکس به گالری شخصی")
    }
    if (galleryStatus.isNotBlank()) Text(galleryStatus, color = Neon, fontSize = 12.sp)
    galleryPhotos.forEach { GalleryPhotoTile(it) }
    Spacer(Modifier.height(18.dp))
    Text("حساب کاربری", color = Gold, fontSize = 22.sp, fontWeight = FontWeight.Bold)
    Text("نام: " + (prefs.getString("firstName_" + phone, "—") ?: "—"), color = White, fontSize = 15.sp)
    Text("نام خانوادگی: " + (prefs.getString("lastName_" + phone, "—") ?: "—"), color = White, fontSize = 15.sp)
    Text("نام مستعار: " + (prefs.getString("nickname_" + phone, "—") ?: "—"), color = White, fontSize = 15.sp)
    Text("تاریخ تولد: " + (prefs.getString("birthDate_" + phone, "—") ?: "—"), color = White, fontSize = 15.sp)
    Text("ایمیل: " + (prefs.getString("email_" + phone, "—") ?: "—"), color = White, fontSize = 15.sp)
    Text("شماره موبایل: +$phone", color = White, fontSize = 15.sp)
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
}
