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
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

/**
 * Mafia Visual Engine 1.0 — Cinematic tier.
 *
 * One Canvas, shared animation clocks and a deterministic particle field.
 * No bitmap decoding, runtime blur, shaders, or per-particle animation jobs.
 */
@Composable
internal fun CinematicBackground(profile: MafiaPerformanceProfile, modifier: Modifier = Modifier) {
    val transition = rememberInfiniteTransition(label = "mafia-visual-engine")
    val drift by transition.animateFloat(
        initialValue = 0f,
        targetValue = if (profile.animationsEnabled) 1f else 0f,
        animationSpec = infiniteRepeatable(
            animation = if (profile.animationsEnabled) tween(32000, easing = LinearEasing) else tween(0),
            repeatMode = RepeatMode.Restart
        ),
        label = "cinematic-drift"
    )
    val breathe by transition.animateFloat(
        initialValue = 0.78f,
        targetValue = if (profile.animationsEnabled) 1f else 0f,
        animationSpec = infiniteRepeatable(
            animation = if (profile.animationsEnabled) tween(5200, easing = LinearEasing) else tween(0),
            repeatMode = RepeatMode.Reverse
        ),
        label = "ambient-light"
    )

    Canvas(modifier = modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        if (w <= 0f || h <= 0f) return@Canvas

        val tau = 2f * PI.toFloat()
        val center = Offset(w * 0.5f, h * 0.46f)

        // Deep charcoal stage with a subtle vertical cinematic falloff.
        drawRect(
            brush = Brush.verticalGradient(
                0f to Color(0xFFFFFFFF),
                0.48f to Color(0xFFF8F6FD),
                1f to Color(0xFFF0EBFA),
                startY = 0f,
                endY = h
            )
        )

        // Two slowly shifting light volumes create layered depth.
        val burgundyCenter = Offset(
            w * (0.16f + 0.10f * sin(drift * tau)),
            h * (0.20f + 0.025f * cos(drift * tau))
        )
        val burgundyRadius = w * 0.78f
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(
                    Color(0x557C3AED).copy(alpha = 0.34f * breathe),
                    Color(0x227C3AED),
                    Color.Transparent
                ),
                center = burgundyCenter,
                radius = burgundyRadius
            ),
            radius = burgundyRadius,
            center = burgundyCenter
        )

        val goldCenter = Offset(w * (0.91f - 0.035f * sin(drift * tau)), h * 0.78f)
        val goldRadius = w * 0.62f
        drawCircle(
            brush = Brush.radialGradient(
                colors = listOf(Color(0x2AAB8BFA), Color(0x149D7AE8), Color.Transparent),
                center = goldCenter,
                radius = goldRadius
            ),
            radius = goldRadius,
            center = goldCenter
        )

        // Atmospheric shafts of light; narrow and low-opacity to preserve legibility.
        for (i in 0..3) {
            val baseX = w * (0.08f + i * 0.29f)
            val sweep = sin(drift * tau + i * 0.9f) * w * 0.035f
            drawLine(
                brush = Brush.verticalGradient(
                    colors = listOf(Color.Transparent, Color(0x147C3AED), Color.Transparent),
                    startY = 0f,
                    endY = h * 0.88f
                ),
                start = Offset(baseX + sweep, 0f),
                end = Offset(baseX - w * 0.10f + sweep, h * 0.88f),
                strokeWidth = w * 0.075f
            )
        }

        // Restrained orbital arcs suggest a premium game-stage interface.
        val orbitSize = Size(w * 0.82f, w * 0.82f)
        val orbitTopLeft = Offset(w * 0.50f - orbitSize.width / 2f, h * 0.36f - orbitSize.height / 2f)
        drawArc(
            color = Color(0x227C3AED),
            startAngle = -34f + drift * 24f,
            sweepAngle = 78f,
            useCenter = false,
            topLeft = orbitTopLeft,
            size = orbitSize,
            style = Stroke(width = 1.2f)
        )
        drawArc(
            color = Color(0x1A8B5CF6),
            startAngle = 142f - drift * 18f,
            sweepAngle = 54f,
            useCenter = false,
            topLeft = orbitTopLeft,
            size = orbitSize,
            style = Stroke(width = 1f)
        )

        // Fixed particle field. A single shared clock animates all 22 particles.
        for (i in 0 until profile.particleCount) {
            val seed = i.toFloat()
            val xBase = ((i * 37 + 11) % 101) / 101f
            val yBase = ((i * 61 + 7) % 97) / 97f
            val speed = 0.022f + (i % 5) * 0.006f
            val x = ((xBase + drift * speed + 1f) % 1f) * w
            val y = ((yBase + drift * (speed * 0.72f) + 1f) % 1f) * h
            val pulse = 0.28f + 0.42f * (0.5f + 0.5f * sin(drift * tau + seed))
            val radius = if (i % 6 == 0) 2.0f else 1.05f
            val tint = if (i % 4 == 0) Color(0xFF8B5CF6) else Color(0xFFB79AF2)
            drawCircle(
                color = tint.copy(alpha = pulse * if (i % 4 == 0) 0.42f else 0.30f),
                radius = radius,
                center = Offset(x, y)
            )
        }

        // Fine horizon accents and a soft vignette focus attention toward the center.
        drawLine(
            color = Color(0x267C3AED),
            start = Offset(w * 0.07f, h * 0.31f),
            end = Offset(w * 0.93f, h * 0.31f),
            strokeWidth = 1f
        )
        drawLine(
            color = Color(0x12E7B85B),
            start = Offset(w * 0.16f, h * 0.315f),
            end = Offset(w * 0.84f, h * 0.315f),
            strokeWidth = 1f
        )
        drawRect(
            brush = Brush.radialGradient(
                colors = listOf(Color.Transparent, Color(0x087C3AED), Color(0x12A78BFA)),
                center = center,
                radius = maxOf(w, h) * 0.78f
            )
        )
    }
}
