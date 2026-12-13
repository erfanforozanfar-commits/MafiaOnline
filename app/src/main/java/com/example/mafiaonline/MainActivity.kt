
package com.example.mafiaonline

import android.os.Bundle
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

private val Background = Color(0xFF09070D)
private val SurfaceDark = Color(0xFF171021)
private val Purple = Color(0xFF843BE8)
private val Neon = Color(0xFFBD85FF)
private val Gold = Color(0xFFE7B85B)
private val White = Color(0xFFF1EAF8)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MafiaApp()
        }
    }
}

@Composable
fun MafiaApp() {
    var page by remember { mutableStateOf("خانه") }

    CompositionLocalProvider(
        LocalLayoutDirection provides LayoutDirection.Rtl
    ) {
        Scaffold(
            containerColor = Background,
            bottomBar = {
                NavigationBar(
                    containerColor = SurfaceDark
                ) {
                    listOf(
                        "خانه",
                        "بازی",
                        "چت",
                        "فروشگاه",
                        "پروفایل"
                    ).forEach { item ->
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
                            colors =
                                NavigationBarItemDefaults.colors(
                                    selectedIconColor = Neon,
                                    selectedTextColor = Neon,
                                    indicatorColor =
                                        Purple.copy(alpha = 0.25f),
                                    unselectedTextColor = White
                                )
                        )
                    }
                }
            }
        ) { padding ->
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .padding(16.dp)
            ) {
                when (page) {
                    "خانه" -> HomePage {
                        page = it
                    }

                    "بازی" -> RoomsPage()
                    "چت" -> ChatPage()
                    "فروشگاه" -> ShopPage()
                    "پروفایل" -> ProfilePage()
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
fun GameCard(
    title: String,
    description: String,
    onClick: () -> Unit = {}
) {
    Card(
        onClick = onClick,
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 7.dp),
        colors = CardDefaults.cardColors(
            containerColor = SurfaceDark
        ),
        shape = RoundedCornerShape(18.dp)
    ) {
        Column(
            modifier = Modifier.padding(18.dp)
        ) {
            Text(
                text = title,
                color = Neon,
                fontSize = 19.sp,
                fontWeight = FontWeight.Bold
            )

            Spacer(Modifier.height(7.dp))

            Text(
                text = description,
                color = White,
                fontSize = 14.sp
            )
        }
    }
}

@Composable
fun HomePage(onNavigate: (String) -> Unit) {
    Header("MAFIA ONLINE")

    Text(
        "به دنیای مافیا خوش آمدی!",
        color = White,
        fontSize = 20.sp
    )

    Spacer(Modifier.height(18.dp))

    GameCard(
        "🎮 اتاق‌های بازی",
        "ورود به بازی آنلاین"
    ) {
        onNavigate("بازی")
    }

    GameCard(
        "🎙 اتاق صوتی",
        "گفت‌وگو با بازیکنان"
    )

    GameCard(
        "💬 دوستان و چت",
        "ارتباط با دوستان"
    ) {
        onNavigate("چت")
    }

    GameCard(
        "🛍 فروشگاه",
        "خرید آواتار و استیکر"
    ) {
        onNavigate("فروشگاه")
    }

    GameCard(
        "👤 پروفایل",
        "مشاهده حساب کاربری"
    ) {
        onNavigate("پروفایل")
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
fun ProfilePage() {
    Header("پروفایل بازیکن")

    Text(
        "👑 MafiaKing",
        color = Gold,
        fontSize = 24.sp,
        fontWeight = FontWeight.Bold
    )

    Spacer(Modifier.height(15.dp))

    GameCard("سطح بازیکن", "سطح ۱")
    GameCard("سکه‌ها", "۰ سکه")
    GameCard("دوستان", "۰ دوست")
    GameCard("تنظیمات", "مدیریت حساب کاربری")
}
