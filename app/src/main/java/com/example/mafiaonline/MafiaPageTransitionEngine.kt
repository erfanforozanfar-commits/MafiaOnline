package com.example.mafiaonline

import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize

/**
 * Lightweight, shared page transition for Mafia Online.
 * Crossfades page content without custom bitmap layers or infinite animations.
 */
@Composable
fun MafiaPageTransition(
    pageKey: String,
    modifier: Modifier = Modifier,
    content: @Composable (String) -> Unit
) {
    Crossfade(
        targetState = pageKey,
        modifier = modifier,
        animationSpec = tween(
            durationMillis = 260,
            easing = FastOutSlowInEasing
        ),
        label = "mafiaPageTransition"
    ) { targetPage ->
        Box(Modifier.fillMaxSize()) {
            content(targetPage)
        }
    }
}
