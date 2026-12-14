package com.example.mafiaonline

import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.airbnb.lottie.compose.LottieAnimation
import com.airbnb.lottie.compose.LottieCompositionSpec
import com.airbnb.lottie.compose.LottieConstants
import com.airbnb.lottie.compose.animateLottieCompositionAsState
import com.airbnb.lottie.compose.rememberLottieComposition

private val IdentityViolet = Color(0xFF9B5CFA)
private val IdentityGold = Color(0xFFE9C477)
private val IdentityWhite = Color(0xFFF8F4FF)
private val IdentityMuted = Color(0xFFBBAFCB)

/** Premium identity panel. Membership date comes from Firestore document createTime. */
@Composable
fun MafiaPlayerIdentityEngine(
    avatar: ImageBitmap?,
    firstName: String,
    lastName: String,
    nickname: String,
    username: String,
    uid: String,
    bio: String,
    favoriteRole: String,
    memberSince: String,
    accountStatus: String,
    completionPercent: Int,
    uploadingPhoto: Boolean,
    onChangePhoto: () -> Unit,
    onEditProfile: () -> Unit
) {
    val transition = rememberInfiniteTransition(label = "player-identity-glow")
    val glow by transition.animateFloat(
        initialValue = 0.28f,
        targetValue = 0.82f,
        animationSpec = infiniteRepeatable(tween(2300), RepeatMode.Reverse),
        label = "identity-glow"
    )
    val profileGlowComposition by rememberLottieComposition(
        LottieCompositionSpec.RawRes(R.raw.mafia_profile_glow)
    )
    val profileGlowProgress by animateLottieCompositionAsState(
        composition = profileGlowComposition,
        iterations = LottieConstants.IterateForever,
        isPlaying = profileGlowComposition != null
    )
    val fullName = listOf(firstName.trim(), lastName.trim()).filter { it.isNotBlank() }.joinToString(" ")
    val joinedDate = memberSince.take(10).replace('-', '/').map { ch ->
        when (ch) {
            '0' -> '۰'; '1' -> '۱'; '2' -> '۲'; '3' -> '۳'; '4' -> '۴'
            '5' -> '۵'; '6' -> '۶'; '7' -> '۷'; '8' -> '۸'; '9' -> '۹'
            else -> ch
        }
    }.joinToString("").ifBlank { "نامشخص" }

    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(28.dp),
        color = Color(0xFF15101E),
        border = androidx.compose.foundation.BorderStroke(1.dp, IdentityGold.copy(alpha = 0.58f)),
        shadowElevation = 18.dp
    ) {
        Box {
            Box(
                Modifier.matchParentSize().background(
                    Brush.linearGradient(listOf(Color(0xFF392052), Color(0xFF1A1328), Color(0xFF100D18)))
                )
            )
            Canvas(Modifier.matchParentSize()) {
                drawCircle(
                    color = IdentityViolet.copy(alpha = glow * 0.12f),
                    radius = size.width * 0.58f,
                    center = androidx.compose.ui.geometry.Offset(size.width * 0.98f, size.height * 0.02f)
                )
                drawLine(
                    color = IdentityGold.copy(alpha = glow * 0.22f),
                    start = androidx.compose.ui.geometry.Offset(size.width * 0.52f, 0f),
                    end = androidx.compose.ui.geometry.Offset(size.width, size.height * 0.48f),
                    strokeWidth = 1.dp.toPx()
                )
            }
            Column(
                Modifier.fillMaxWidth().padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(13.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column {
                        Text("PLAYER IDENTITY", color = IdentityGold, fontSize = 10.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 1.8.sp)
                        Text("کارت هویت بازیکن", color = IdentityWhite, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                    }
                    Spacer(Modifier.weight(1f))
                    LottieAnimation(
                        composition = profileGlowComposition,
                        progress = { profileGlowProgress },
                        modifier = Modifier.size(42.dp)
                    )
                    Surface(
                        color = Color(0xFF1B3A2D),
                        shape = RoundedCornerShape(50.dp),
                        border = androidx.compose.foundation.BorderStroke(1.dp, Color(0xFF69D69A).copy(alpha = 0.7f))
                    ) {
                        Row(Modifier.padding(horizontal = 10.dp, vertical = 6.dp), verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                            Box(Modifier.size(7.dp).background(Color(0xFF69D69A), CircleShape))
                            Text(accountStatus, color = Color(0xFF9AF0BC), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Box(Modifier.size(104.dp), contentAlignment = Alignment.Center) {
                        Canvas(Modifier.fillMaxSize()) {
                            drawCircle(IdentityViolet.copy(alpha = glow * 0.25f), radius = size.minDimension * 0.49f)
                            drawCircle(IdentityGold.copy(alpha = glow), radius = size.minDimension * 0.46f,
                                style = androidx.compose.ui.graphics.drawscope.Stroke(3.dp.toPx()))
                            drawCircle(IdentityWhite.copy(alpha = 0.72f), radius = size.minDimension * 0.39f,
                                style = androidx.compose.ui.graphics.drawscope.Stroke(1.dp.toPx()))
                        }
                        if (avatar != null) {
                            Image(bitmap = avatar, contentDescription = "تصویر پروفایل بازیکن",
                                modifier = Modifier.size(76.dp).clip(CircleShape).border(2.dp, IdentityGold, CircleShape),
                                contentScale = androidx.compose.ui.layout.ContentScale.Crop)
                        } else {
                            Box(Modifier.size(76.dp).clip(CircleShape).background(Color(0xFF342343))
                                .border(2.dp, IdentityGold, CircleShape), contentAlignment = Alignment.Center) {
                                Text("♟", color = IdentityGold, fontSize = 36.sp)
                            }
                        }
                    }
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text(nickname.ifBlank { "بازیکن مافیا" }, color = IdentityWhite, fontSize = 20.sp,
                            fontWeight = FontWeight.ExtraBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Text("@$username", color = Color(0xFFD8B8FF), fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        Text(fullName.ifBlank { "نام و نام خانوادگی ثبت نشده" }, color = IdentityMuted,
                            fontSize = 11.sp, maxLines = 2, overflow = TextOverflow.Ellipsis)
                        Surface(color = IdentityGold.copy(alpha = 0.13f), shape = RoundedCornerShape(50.dp),
                            border = androidx.compose.foundation.BorderStroke(1.dp, IdentityGold.copy(alpha = 0.42f))) {
                            Text("نقش محبوب: $favoriteRole", color = IdentityGold, fontSize = 10.sp,
                                fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 9.dp, vertical = 5.dp))
                        }
                    }
                }
                Surface(
                    modifier = Modifier.fillMaxWidth(),
                    color = Color.White.copy(alpha = 0.055f),
                    shape = RoundedCornerShape(17.dp),
                    border = androidx.compose.foundation.BorderStroke(1.dp, Color.White.copy(alpha = 0.10f))
                ) {
                    Column(Modifier.padding(13.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        IdentityInfoRow("شناسه کاربری", uid.take(12).uppercase().ifBlank { "نامشخص" })
                        IdentityInfoRow("تاریخ عضویت", joinedDate)
                        IdentityInfoRow("بیوگرافی", bio.ifBlank { "هنوز بیوگرافی ثبت نشده" })
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text("تکمیل هویت", color = IdentityMuted, fontSize = 10.sp)
                            Spacer(Modifier.weight(1f))
                            Text("$completionPercent٪", color = IdentityGold, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        }
                        androidx.compose.material3.LinearProgressIndicator(
                            progress = { completionPercent.coerceIn(0, 100) / 100f },
                            modifier = Modifier.fillMaxWidth().height(5.dp).clip(RoundedCornerShape(8.dp)),
                            color = IdentityViolet, trackColor = Color.White.copy(alpha = 0.10f)
                        )
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    MafiaAnimatedButton(
                        onClick = onChangePhoto, enabled = !uploadingPhoto, modifier = Modifier.weight(1f),
                        shape = RoundedCornerShape(13.dp),
                        colors = ButtonDefaults.buttonColors(containerColor = IdentityViolet)
                    ) {
                        if (uploadingPhoto) CircularProgressIndicator(Modifier.size(16.dp), color = IdentityWhite, strokeWidth = 2.dp)
                        else Text("تغییر تصویر", color = IdentityWhite, fontSize = 11.sp)
                    }
                    OutlinedButton(onClick = onEditProfile, modifier = Modifier.weight(1f),
                        shape = RoundedCornerShape(13.dp),
                        border = androidx.compose.foundation.BorderStroke(1.dp, IdentityGold.copy(alpha = 0.75f)),
                        colors = ButtonDefaults.outlinedButtonColors(contentColor = IdentityGold)
                    ) { Text("ویرایش هویت", fontSize = 11.sp) }
                }
            }
        }
    }
}

@Composable
private fun IdentityInfoRow(label: String, value: String) {
    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(3.dp)) {
        Text(label, color = IdentityMuted, fontSize = 10.sp, fontWeight = FontWeight.Medium)
        Text(value, color = IdentityWhite, fontSize = 12.sp, fontWeight = FontWeight.SemiBold,
            maxLines = 2, overflow = TextOverflow.Ellipsis)
    }
}
