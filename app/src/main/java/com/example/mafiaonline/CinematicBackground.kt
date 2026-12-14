package com.example.mafiaonline

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import kotlin.math.PI
import kotlin.math.sin

/**
 * Lightweight cinematic backdrop for Mafia Online.
 *
 * Uses a single Compose Canvas, a small fixed particle set and gradients.
 * No bitmap decoding, runtime blur, or per-particle animation objects.
 */
@Composable
internal fun CinematicBackground(modifier: Modifier = Modifier) {
    val transition = rememberInfiniteTransition(label = "mafia-cinematic-background")
    val phase by transition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 26000, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "ambient-drift"
    )

    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        if (w <= 0f || h <= 0f) return@Canvas

        // Deep charcoal base with a restrained burgundy cinematic horizon.
        drawRect(
            brush = Brush.verticalGradient(
                0f to Color(0xFF100A10),
                0.46f to Color(0xFF09070B),
                1f to Color(0xFF050509),
                startY = 0f,
                endY = h
            )
        )

        val glowX = w * (0.18f + 0.08f * sin(phase * (2f * PI.toFloat())))
        val glowY = h * 0.22f
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(Color(0x557A2036), Color(0x227A2036), Color.Transparent),
                center = Offset(glowX, glowY),
                radius = w * 0.72f
            ),
            radius = w * 0.72f,
            center = Offset(glowX, glowY)
        )
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(Color(0x22C18A43), Color(0x0AE7B85B), Color.Transparent),
                center = Offset(w * 0.92f, h * 0.76f),
                radius = w * 0.58f
            ),
            radius = w * 0.58f,
            center = Offset(w * 0.92f, h * 0.76f)
        )

        // Faint architectural light beams add depth without expensive blur.
        val beamShift = phase * w * 0.12f
        for (i in 0..2) {
            val x = w * (0.16f + i * 0.34f) + beamShift
            drawLine(
                brush = Brush.verticalGradient(
                    colors = listOf(Color.Transparent, Color(0x087A2036), Color.Transparent),
                    startY = 0f,
                    endY = h * 0.82f
                ),
                start = Offset(x, 0f),
                end = Offset(x - w * 0.12f, h * 0.82f),
                strokeWidth = w * 0.12f
            )
        }

        // A fixed deterministic particle field; only its shared phase moves.
        for (i in 0 until 16) {
            val seed = i.toFloat()
            val xBase = ((i * 37) % 97) / 97f
            val yBase = ((i * 61) % 89) / 89f
            val drift = phase * (0.045f + (i % 4) * 0.012f)
            val x = ((xBase + drift + 1f) % 1f) * w
            val y = ((yBase + phase * (0.035f + (i % 3) * 0.012f) + 1f) % 1f) * h
            val pulse = 0.35f + 0.35f * (0.5f + 0.5f * sin((phase * 2f * PI.toFloat()) + seed))
            val radius = if (i % 5 == 0) 2.2f else 1.15f
            drawCircle(
                color = if (i % 3 == 0) Color(0xFFE7B85B).copy(alpha = pulse * 0.48f)
                    else Color(0xFFB65A70).copy(alpha = pulse * 0.34f),
                radius = radius,
                center = Offset(x, y)
            )
        }

        // Soft edge vignette keeps attention on the content.
        drawRect(
            brush = Brush.radialGradient(
                colors = listOf(Color.Transparent, Color(0x55000000), Color(0x99000000)),
                center = Offset(w * 0.5f, h * 0.46f),
                radius = maxOf(w, h) * 0.78f
            )
        )

        // Fine gold horizon line, intentionally subtle.
        drawLine(
            color = Color(0x147A2036),
            start = Offset(w * 0.08f, h * 0.30f),
            end = Offset(w * 0.92f, h * 0.30f),
            strokeWidth = 1f
        )
    }
}
