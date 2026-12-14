package com.example.mafiaonline

import android.app.ActivityManager
import android.content.Context
import android.os.PowerManager
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext

/**
 * Runtime performance policy for Mafia Online visual effects.
 * Keeps the visual quality on capable devices and reduces decorative work
 * on low-RAM devices or while Android battery saver is active.
 */
internal data class MafiaPerformanceProfile(
    val animationsEnabled: Boolean,
    val particleCount: Int,
    val lowResourceMode: Boolean
)

@Composable
internal fun rememberMafiaPerformanceProfile(): MafiaPerformanceProfile {
    val context = LocalContext.current
    return remember(context) {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val powerManager = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val lowRam = activityManager.isLowRamDevice
        val batterySaver = powerManager.isPowerSaveMode
        val reduceEffects = lowRam || batterySaver
        MafiaPerformanceProfile(
            animationsEnabled = !reduceEffects,
            particleCount = when {
                lowRam -> 6
                batterySaver -> 10
                else -> 22
            },
            lowResourceMode = reduceEffects
        )
    }
}
