package com.example.mafiaonline

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.slideInVertically
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val ProfileViolet = Color(0xFF9A55F5)
private val ProfileLilac = Color(0xFFD4A8FF)
private val ProfileGold = Color(0xFFE7B85B)
private val ProfileInk = Color(0xFF100B19)
private val ProfileGlass = Color(0xB820172D)

/** Seven coordinated, lightweight Compose profile effects and panels. */
@Composable
fun MafiaProfileVisualSuite(
    avatar: ImageBitmap?,
    nickname: String,
    uid: String,
    favoriteRole: String,
    completionPercent: Int
) {
    val transition = rememberInfiniteTransition(label = "profile-atmosphere")
    val glow by transition.animateFloat(
        initialValue = 0.30f,
        targetValue = 0.82f,
        animationSpec = infiniteRepeatable(tween(1900), RepeatMode.Reverse),
        label = "avatar-glow"
    )
    val reveal by transition.animateFloat(
        initialValue = 0.94f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(tween(2400), RepeatMode.Reverse),
        label = "ambient-scale"
    )

    AnimatedVisibility(
        visible = true,
        enter = fadeIn(tween(420)) + slideInVertically(tween(420)) { it / 12 }
    ) {
        Column(
            modifier = Modifier.fillMaxWidth(),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // Identity is rendered by MafiaPlayerIdentityEngine directly in ProfilePage.
            // 3) Level and XP: deliberately marked as preview until game-result data exists.
            ProfileEnginePanel(title = "سطح و تجربه", subtitle = "سیستم امتیازدهی پس از اتصال نتایج واقعی مسابقات فعال می‌شود") {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Text("سطح ۱ · نمایشی", color = ProfileGold, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.weight(1f))
                    Text("XP: —", color = ProfileLilac, fontSize = 12.sp)
                }
                LinearProgressIndicator(
                    progress = { 0f },
                    modifier = Modifier.fillMaxWidth().height(6.dp).clip(RoundedCornerShape(8.dp)),
                    color = ProfileViolet,
                    trackColor = Color.White.copy(alpha = 0.10f)
                )
            }

            // 4) Badges and medals: locked until verified game achievements are available.
            ProfileEnginePanel(title = "نشان‌ها و مدال‌ها", subtitle = "افتخارات فقط پس از ثبت و تأیید مسابقات اعطا می‌شوند") {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("♛" to "قهرمان", "★" to "ستاره", "♜" to "استراتژیست").forEach { (symbol, label) ->
                        Column(
                            Modifier.weight(1f).clip(RoundedCornerShape(14.dp))
                                .background(Color.White.copy(alpha = 0.045f)).padding(vertical = 12.dp),
                            horizontalAlignment = Alignment.CenterHorizontally
                        ) {
                            Text(symbol, color = ProfileGold.copy(alpha = 0.48f), fontSize = 23.sp)
                            Text("قفل", color = Color.White.copy(alpha = 0.52f), fontSize = 9.sp, fontWeight = FontWeight.Bold)
                            Text(label, color = Color.White.copy(alpha = 0.72f), fontSize = 9.sp)
                        }
                    }
                }
            }

            // 5) Real statistics placeholder; never fabricate match totals or win rates.
            ProfileEnginePanel(title = "آمار عملکرد", subtitle = "آمار پس از اتصال رویدادهای پایان بازی نمایش داده می‌شود") {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    ProfileMiniValue("بازی‌ها", "—")
                    ProfileMiniValue("بردها", "—")
                    ProfileMiniValue("نرخ برد", "—")
                }
            }

            // 6) Atmospheric canvas: no image decoding, blur, or external rendering engine.
            Surface(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(20.dp),
                color = ProfileInk,
                border = androidx.compose.foundation.BorderStroke(1.dp, ProfileViolet.copy(alpha = 0.35f))
            ) {
                Box(Modifier.height(68.dp).fillMaxWidth()) {
                    Canvas(Modifier.fillMaxSize()) {
                        val points = listOf(
                            0.10f to 0.35f, 0.27f to 0.70f, 0.48f to 0.25f,
                            0.69f to 0.58f, 0.88f to 0.32f
                        )
                        points.forEachIndexed { index, point ->
                            drawCircle(
                                color = if (index % 2 == 0) ProfileLilac.copy(alpha = glow * 0.65f) else ProfileGold.copy(alpha = glow * 0.48f),
                                radius = (2.0f + index % 2) * reveal,
                                center = androidx.compose.ui.geometry.Offset(size.width * point.first, size.height * point.second)
                            )
                        }
                        drawLine(
                            ProfileViolet.copy(alpha = glow * 0.42f),
                            androidx.compose.ui.geometry.Offset(size.width * 0.06f, size.height * 0.82f),
                            androidx.compose.ui.geometry.Offset(size.width * 0.94f, size.height * 0.18f),
                            strokeWidth = 1.dp.toPx()
                        )
                    }
                    Column(Modifier.align(Alignment.Center), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text("MAFIA PROFILE", color = ProfileGold, fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 2.sp)
                        Text("CINEMATIC ATMOSPHERE", color = Color.White.copy(alpha = 0.65f), fontSize = 8.sp, letterSpacing = 1.3.sp)
                    }
                }
            }

            // 7) Motion: animated entrance above plus animated ambient elements.
            Text(
                "افکت‌های حرکتی و نورپردازی بهینه‌شده برای رابط اندروید",
                modifier = Modifier.fillMaxWidth(),
                color = Color.White.copy(alpha = 0.52f),
                fontSize = 9.sp,
                textAlign = TextAlign.Center
            )
        }
    }
}

@Composable
private fun ProfileEnginePanel(
    title: String,
    subtitle: String,
    content: @Composable ColumnScope.() -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = ProfileGlass),
        border = androidx.compose.foundation.BorderStroke(1.dp, ProfileLilac.copy(alpha = 0.20f))
    ) {
        Column(
            Modifier.fillMaxWidth().padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(9.dp),
            content = {
                Text(title, color = ProfileGold, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                Text(subtitle, color = Color.White.copy(alpha = 0.58f), fontSize = 9.sp)
                content()
            }
        )
    }
}

@Composable
private fun RowScope.ProfileMiniValue(label: String, value: String) {
    Column(
        Modifier.weight(1f).clip(RoundedCornerShape(12.dp))
            .background(Color.White.copy(alpha = 0.045f)).padding(10.dp),
        verticalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        Text(label, color = Color.White.copy(alpha = 0.58f), fontSize = 9.sp)
        Text(value, color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}
