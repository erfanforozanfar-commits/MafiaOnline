package com.example.mafiaonline

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Shared visual system for Mafia Online, paired with the cinematic Canvas background engine.
 * Uses static gradients and a single restrained shadow per surface;
 * it deliberately avoids continuously-running animations and blur layers.
 */
internal object MafiaGraphicsEngine {
    const val VERSION = "1.0"

    val background = Color(0xFF08070B)
    val surface = Color(0xFF171018)
    val elevatedSurface = Color(0xFF24121B)
    val burgundy = Color(0xFF7A2036)
    val gold = Color(0xFFE7B85B)
    val textPrimary = Color(0xFFF0E7DF)
    val textMuted = Color(0xFFBBAEB0)

    val pageBrush = Brush.verticalGradient(
        colors = listOf(Color(0xFF160D13), background)
    )

    val heroBrush = Brush.linearGradient(
        colors = listOf(Color(0xFF4A1725), Color(0xFF1B0D13), background)
    )

    val glassBrush = Brush.linearGradient(
        colors = listOf(Color(0xF2261720), Color(0xF20E0B10), Color(0xF21C1018))
    )

    val glassBorder = Brush.linearGradient(
        colors = listOf(Color(0x99E7B85B), Color(0x557A2036), Color(0x66E7B85B))
    )
}

internal fun Modifier.mafiaGlassSurface(
    radius: Dp = 18.dp,
    elevation: Dp = 8.dp
): Modifier {
    val shape = RoundedCornerShape(radius)
    return this
        .shadow(elevation, shape, clip = false)
        .clip(shape)
        .background(MafiaGraphicsEngine.glassBrush, shape)
        .border(1.dp, MafiaGraphicsEngine.glassBorder, shape)
}
