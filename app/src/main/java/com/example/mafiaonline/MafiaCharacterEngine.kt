package com.example.mafiaonline

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.AnimationSpec
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private data class MafiaCharacterStyle(
    val name: String,
    val role: String,
    val accent: Color,
    val coat: Color,
    val mark: String
)

/** Lightweight vector character renderer: no remote images or bitmap assets required. */
@Composable
private fun MafiaCharacterPortrait(style: MafiaCharacterStyle, floatY: Float, modifier: Modifier = Modifier) {
    Box(modifier = modifier, contentAlignment = Alignment.Center) {
        Canvas(Modifier.size(104.dp)) {
            val cx = size.width / 2f
            val cy = size.height / 2f
            drawCircle(
                brush = Brush.radialGradient(listOf(style.accent.copy(alpha = 0.25f), Color.Transparent)),
                radius = size.minDimension * 0.49f,
                center = Offset(cx, cy)
            )
            drawCircle(
                color = style.accent.copy(alpha = 0.7f),
                radius = size.minDimension * 0.43f,
                center = Offset(cx, cy),
                style = androidx.compose.ui.graphics.drawscope.Stroke(width = 2.dp.toPx())
            )
            // Shoulders and coat silhouette
            drawRoundRect(
                brush = Brush.verticalGradient(listOf(style.coat, Color(0xFF09070D))),
                topLeft = Offset(size.width * 0.18f, size.height * 0.57f + floatY),
                size = androidx.compose.ui.geometry.Size(size.width * 0.64f, size.height * 0.39f),
                cornerRadius = androidx.compose.ui.geometry.CornerRadius(size.width * 0.22f)
            )
            // Neck and face
            drawRoundRect(
                color = Color(0xFFB77D69),
                topLeft = Offset(size.width * 0.43f, size.height * 0.48f + floatY),
                size = androidx.compose.ui.geometry.Size(size.width * 0.14f, size.height * 0.18f),
                cornerRadius = androidx.compose.ui.geometry.CornerRadius(size.width * 0.04f)
            )
            drawCircle(
                color = Color(0xFFD4A18A),
                radius = size.width * 0.19f,
                center = Offset(cx, size.height * 0.39f + floatY)
            )
            // Hair / hat shadow
            drawArc(
                color = Color(0xFF171018),
                startAngle = 180f,
                sweepAngle = 180f,
                useCenter = true,
                topLeft = Offset(size.width * 0.29f, size.height * 0.17f + floatY),
                size = androidx.compose.ui.geometry.Size(size.width * 0.42f, size.height * 0.31f)
            )
            drawLine(
                color = style.accent.copy(alpha = 0.85f),
                start = Offset(size.width * 0.36f, size.height * 0.72f + floatY),
                end = Offset(size.width * 0.64f, size.height * 0.72f + floatY),
                strokeWidth = 2.dp.toPx()
            )
        }
        Box(
            Modifier.align(Alignment.BottomCenter).padding(bottom = 1.dp)
                .clip(CircleShape).background(Color(0xDD100B14))
                .border(1.dp, style.accent.copy(alpha = 0.8f), CircleShape)
                .padding(horizontal = 8.dp, vertical = 3.dp)
        ) {
            Text(style.mark, color = style.accent, fontSize = 10.sp, fontWeight = FontWeight.Black)
        }
    }
}

@Composable
internal fun MafiaCharacterShowcase(profile: MafiaPerformanceProfile, modifier: Modifier = Modifier) {
    val motion = rememberInfiniteTransition(label = "character-showcase")
    val floatAnimationSpec: AnimationSpec<Float> =
        if (profile.animationsEnabled) {
            infiniteRepeatable(
                animation = tween(2200, easing = FastOutSlowInEasing),
                repeatMode = RepeatMode.Reverse
            )
        } else {
            tween(durationMillis = 0)
        }
    val floatY by motion.animateFloat(
        initialValue = 0f,
        targetValue = if (profile.animationsEnabled) -5f else 0f,
        animationSpec = floatAnimationSpec,
        label = "shared-character-float"
    )
    val characters = listOf(
        MafiaCharacterStyle("رئیس مافیا", "رهبر", Color(0xFFE7B85B), Color(0xFF4A1725), "♛"),
        MafiaCharacterStyle("کارآگاه", "شهروند", Color(0xFF8C6BDA), Color(0xFF242044), "⌕"),
        MafiaCharacterStyle("پزشک", "پشتیبان", Color(0xFF65B9A5), Color(0xFF16352F), "✚"),
        MafiaCharacterStyle("مافیا", "مخفی", Color(0xFFCF647B), Color(0xFF421725), "♠")
    )
    Column(modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text("شخصیت‌های بازی", color = Color(0xFFF0E7DF), fontSize = 16.sp, fontWeight = FontWeight.ExtraBold)
            Spacer(Modifier.weight(1f))
            Text("نمایش سینمایی", color = Color(0xFFE7B85B), fontSize = 10.sp, fontWeight = FontWeight.Bold)
        }
        Row(
            Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            characters.forEach { character ->
                Column(
                    Modifier.size(width = 126.dp, height = 158.dp)
                        .clip(RoundedCornerShape(18.dp))
                        .background(Brush.verticalGradient(listOf(Color(0xEE251622), Color(0xF208070B))))
                        .border(1.dp, character.accent.copy(alpha = 0.48f), RoundedCornerShape(18.dp))
                        .padding(9.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    MafiaCharacterPortrait(character, floatY, Modifier.size(104.dp))
                    Text(character.name, color = Color(0xFFF0E7DF), fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    Text(character.role, color = character.accent, fontSize = 9.sp)
                }
            }
        }
    }
}
