package com.example.mafiaonline

import android.os.Bundle
import android.graphics.Color as AndroidColor
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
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

private data class AppSettings(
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
    val endpoint = "https://firestore.googleapis.com/v1/projects/mafia-online-2b4d6/databases/(default)/documents/publicSettings/app?key=AIzaSyDW4G4MSoXBuyXLXA0nSA8jVjOEncdmkBJ0"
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

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MafiaApp() }
    }
}

@Composable
fun MafiaApp() {
    var page by remember { mutableStateOf("خانه") }
    var settings by remember { mutableStateOf(AppSettings()) }
    var accent by remember { mutableStateOf(Neon) }

    LaunchedEffect(Unit) {
        Thread {
            val loaded = try { fetchAppSettings() } catch (_: Exception) { null }
            if (loaded != null) {
                runOnUiThread {
                    settings = loaded
                    accent = try { Color(AndroidColor.parseColor(loaded.primaryColor)) } catch (_: Exception) { Neon }
                }
            }
        }.start()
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
                    "پروفایل" -> ProfilePage { page = it }
                    "پنل مدیریت" -> AdminPage()
                }
            }
        }
    }
}

@Composable
fun Header(title: String) {
    Text(
        text = title,
        color = Neon,
        fontSize = 25.sp,
        fontWeight = FontWeight.Bold,
        modifier = Modifier.padding(vertical = 18.dp)
    )
}

@Composable
fun GameCard(title: String, description: String, onClick: () -> Unit = {}) {
    Card(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth().padding(vertical = 7.dp),
        colors = CardDefaults.cardColors(containerColor = SurfaceDark),
        shape = RoundedCornerShape(18.dp)
    ) {
        Column(modifier = Modifier.padding(18.dp)) {
            Text(text = title, color = Neon, fontSize = 19.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(7.dp))
            Text(text = description, color = White, fontSize = 14.sp)
        }
    }
}

@Composable
fun HomePage(settings: AppSettings, onNavigate: (String) -> Unit) {
    Header(settings.appName.uppercase())
    Text(settings.announcement, color = White, fontSize = 20.sp)
    Spacer(Modifier.height(18.dp))
    GameCard("🎮 اتاق‌های بازی", "ورود به بازی آنلاین") { onNavigate("بازی") }
    GameCard("🎙 اتاق صوتی", "گفت‌وگو با بازیکنان")
    if (settings.showChat) GameCard("💬 دوستان و چت", "ارتباط با دوستان") { onNavigate("چت") }
    if (settings.showShop) GameCard("🛍 فروشگاه", "خرید آواتار و استیکر") { onNavigate("فروشگاه") }
    GameCard("👤 پروفایل", "مشاهده حساب کاربری") { onNavigate("پروفایل") }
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
fun ProfilePage(onNavigate: (String) -> Unit) {
    Header("پروفایل بازیکن")
    Text("👑 MafiaKing", color = Gold, fontSize = 24.sp, fontWeight = FontWeight.Bold)
    Spacer(Modifier.height(15.dp))
    GameCard("سطح بازیکن", "سطح ۱")
    GameCard("سکه‌ها", "۰ سکه")
    GameCard("دوستان", "۰ دوست")
    GameCard("تنظیمات", "مدیریت حساب کاربری")
    Spacer(Modifier.height(10.dp))
    GameCard("🛡 پنل مدیریت", "پیش‌نمایش امکانات مدیریتی نسخه آزمایشی") {
        onNavigate("پنل مدیریت")
    }
}

@Composable
fun AdminPage() {
    Header("🛡 پنل مدیریت")
    Text(
        "پیش‌نمایش مدیریتی Mafia Online 0.2",
        color = Gold,
        fontSize = 15.sp,
        fontWeight = FontWeight.Bold
    )
    Spacer(Modifier.height(8.dp))
    GameCard("👥 مدیریت کاربران", "مشاهده کاربران، اخطار و مسدودسازی")
    GameCard("🎮 مدیریت اتاق‌ها", "مشاهده و مدیریت اتاق‌های بازی")
    GameCard("🛡 مدیران و ناظران", "تعیین نقش مدیر و Moderator")
    GameCard("🚨 گزارش‌ها و شکایت‌ها", "بررسی گزارش‌های بازیکنان")
    GameCard("🪙 مدیریت سکه و فروشگاه", "تنظیم آیتم‌ها، قیمت‌ها و موجودی")
    GameCard("👑 مدیریت VIP", "سطوح ویژه و امکانات اعضا")
    GameCard("🧾 تراکنش‌ها و خریدها", "بررسی سوابق خرید و پرداخت")
    GameCard("📢 پیام همگانی", "ارسال اعلان برای بازیکنان")
    Spacer(Modifier.height(10.dp))
    Text(
        "توجه: این صفحه فعلاً نمایشی است. برای فعال‌سازی واقعی و جلوگیری از دسترسی بازیکنان عادی، باید ورود مدیر، نقش‌های امن Firebase و قوانین دسترسی سرور پیاده‌سازی شوند.",
        color = White,
        fontSize = 12.sp
    )
}
