package com.example.mafiaonline

import android.Manifest
import android.content.pm.PackageManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.graphics.Color
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

private val VoiceBg = Color(0xFFF7F5FC)
private val VoiceCard = Color(0xFFFFFFFF)
private val VoiceBurgundy = Color(0xFF6D28D9)
private val VoiceGold = Color(0xFF6D28D9)
private val VoiceText = Color(0xFF302442)

private suspend fun mafiaGameRequest(roomId: String, token: String, action: String, targetUid: String? = null): JSONObject =
    withContext(Dispatchers.IO) {
        val connection = (URL("https://mafia-online-ai.erfanforozanfar.workers.dev/rooms/$roomId?action=$action").openConnection() as HttpURLConnection).apply {
            requestMethod = "POST"
            connectTimeout = 15000
            readTimeout = 15000
            setRequestProperty("Authorization", "Bearer $token")
            setRequestProperty("Content-Type", "application/json")
            doOutput = true
        }
        try {
            val payload = JSONObject()
            if (targetUid != null) payload.put("targetUid", targetUid)
            connection.outputStream.use { it.write(payload.toString().toByteArray(Charsets.UTF_8)) }
            val code = connection.responseCode
            val stream = if (code in 200..299) connection.inputStream else connection.errorStream
            val json = JSONObject(stream?.bufferedReader()?.use { it.readText() } ?: "{}")
            if (code !in 200..299) throw IllegalStateException(json.optString("error", "درخواست بازی ناموفق بود."))
            json
        } finally {
            connection.disconnect()
        }
    }

@Composable
fun VoiceRoomPage(room: OnlineRoom, session: LoginSession, isHost: Boolean, onBack: () -> Unit) {
    val context = LocalContext.current
    var gameState by remember(room.id, session.uid) { mutableStateOf<JSONObject?>(null) }
    var gameStateError by remember(room.id, session.uid) { mutableStateOf("") }
    var actionBusy by remember(room.id, session.uid) { mutableStateOf(false) }
    var actionMessage by remember(room.id, session.uid) { mutableStateOf("") }
    var secondsRemaining by remember(room.id, session.uid) { mutableIntStateOf(0) }
    val gameScope = rememberCoroutineScope()

    LaunchedEffect(gameState?.optString("phaseDeadline")) {
        val deadline = gameState?.optString("phaseDeadline").orEmpty()
        while (deadline.isNotBlank()) {
            val remaining = ((java.time.Instant.parse(deadline).toEpochMilli() - System.currentTimeMillis()) / 1000L)
                .coerceAtLeast(0L).toInt()
            secondsRemaining = remaining
            if (remaining == 0) break
            delay(1000)
        }
    }

    LaunchedEffect(room.id, session.uid) {
        while (true) {
            try {
                val result = withContext(Dispatchers.IO) {
                    val connection = (URL("https://mafia-online-ai.erfanforozanfar.workers.dev/rooms/${room.id}?action=state").openConnection() as HttpURLConnection).apply {
                        requestMethod = "GET"
                        connectTimeout = 15000
                        readTimeout = 15000
                        setRequestProperty("Authorization", "Bearer ${session.idToken}")
                        setRequestProperty("Content-Type", "application/json")
                    }
                    try {
                        val code = connection.responseCode
                        val stream = if (code in 200..299) connection.inputStream else connection.errorStream
                        val json = JSONObject(stream?.bufferedReader()?.use { it.readText() } ?: "{}")
                        if (code !in 200..299) throw IllegalStateException(json.optString("error", "دریافت وضعیت بازی ناموفق بود."))
                        json
                    } finally { connection.disconnect() }
                }
                gameState = result
                gameStateError = ""
            } catch (error: Exception) {
                gameStateError = error.message ?: "دریافت وضعیت بازی ناموفق بود."
            }
            delay(2500)
        }
    }

    var microphonePermission by remember {
        mutableStateOf(
            context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        )
    }
    val permissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { granted ->
        microphonePermission = granted
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(VoiceBg)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text("MAFIA ONLINE • VOICE ROOM", color = VoiceGold, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                Text(room.name, color = VoiceText, fontSize = 23.sp, fontWeight = FontWeight.ExtraBold)
                Text("کد اتاق: ${room.id}", color = VoiceText.copy(alpha = 0.65f), fontSize = 11.sp)
            }
            TextButton(onClick = onBack) { Text("بازگشت", color = VoiceGold) }
        }

        if (gameState != null) {
            val phase = gameState?.optString("phase", "night") ?: "night"
            val role = gameState?.optString("ownRole", "") ?: ""
            val aliveArray = gameState?.optJSONArray("alivePlayers")
            val aliveUids = (0 until (aliveArray?.length() ?: 0)).mapNotNull { aliveArray?.optString(it) }
            val canChoose = (phase == "voting") || (phase == "night" && role in listOf("مافیا", "پزشک", "کارآگاه"))
            val submitted = gameState?.optBoolean("ownActionSubmitted", false) ?: false
            Surface(
                modifier = Modifier.fillMaxWidth(),
                color = VoiceCard,
                shape = RoundedCornerShape(18.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, VoiceBurgundy.copy(alpha = .7f))
            ) {
                Column(Modifier.padding(15.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                    Text("وضعیت مرحله: " + when (phase) {
                        "night" -> "شب"
                        "day" -> "روز"
                        "voting" -> "رأی‌گیری"
                        "finished" -> "پایان بازی"
                        else -> phase
                    }, color = VoiceGold, fontWeight = FontWeight.Bold)
                    if (phase != "finished" && gameState?.optString("phaseDeadline").orEmpty().isNotBlank()) {
                        val minutes = secondsRemaining / 60
                        val seconds = secondsRemaining % 60
                        Text(
                            if (secondsRemaining > 0) "زمان باقی‌مانده: %02d:%02d".format(minutes, seconds)
                            else "زمان این مرحله به پایان رسیده؛ گرداننده باید مرحله را تعیین تکلیف کند.",
                            color = if (secondsRemaining <= 10) Color(0xFFFF8585) else VoiceGold,
                            fontWeight = FontWeight.Bold,
                            fontSize = 12.sp
                        )
                    }
                    if (gameState?.optString("lastNightResult").orEmpty().isNotBlank())
                        Text(gameState?.optString("lastNightResult") ?: "", color = VoiceText, fontSize = 12.sp)
                    if (gameState?.optString("lastVoteResult").orEmpty().isNotBlank())
                        Text(gameState?.optString("lastVoteResult") ?: "", color = VoiceText, fontSize = 12.sp)
                    if (gameState?.optString("privateResult").orEmpty().isNotBlank())
                        Text("نتیجه محرمانه استعلام: " + gameState?.optString("privateResult"), color = VoiceGold, fontWeight = FontWeight.Bold)
                    if (canChoose) {
                        Text(if (phase == "night") "هدف اقدام شب را انتخاب کن" else "به کدام بازیکن رأی می‌دهی؟",
                            color = VoiceText, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                        if (submitted) Text("انتخاب تو ثبت شده است.", color = Color(0xFF8DD6A5), fontSize = 12.sp)
                        aliveUids.filter { it != session.uid || (phase == "night" && role == "پزشک") }.forEach { target ->
                            OutlinedButton(
                                onClick = {
                                    if (!actionBusy && !submitted) {
                                        actionBusy = true
                                        actionMessage = "در حال ثبت انتخاب..."
                                        gameScope.launch {
                                            try {
                                                mafiaGameRequest(room.id, session.idToken, "submit", target)
                                                actionMessage = "انتخاب با موفقیت ثبت شد."
                                            } catch (error: Exception) {
                                                actionMessage = error.message ?: "ثبت انتخاب ناموفق بود."
                                            } finally { actionBusy = false }
                                        }
                                    }
                                },
                                enabled = !actionBusy && !submitted,
                                modifier = Modifier.fillMaxWidth()
                            ) { Text("انتخاب بازیکن • " + target.take(6), color = VoiceGold) }
                        }
                    }
                    if (isHost && phase in listOf("night", "day", "voting")) {
                        Button(
                            onClick = {
                                if (!actionBusy) {
                                    actionBusy = true
                                    actionMessage = "در حال انتقال مرحله..."
                                    gameScope.launch {
                                        try {
                                            mafiaGameRequest(room.id, session.idToken, "advance")
                                            actionMessage = "مرحله بازی به‌روزرسانی شد."
                                        } catch (error: Exception) {
                                            actionMessage = error.message ?: "انتقال مرحله ناموفق بود."
                                        } finally { actionBusy = false }
                                    }
                                }
                            },
                            enabled = !actionBusy,
                            modifier = Modifier.fillMaxWidth(),
                            colors = ButtonDefaults.buttonColors(containerColor = VoiceBurgundy)
                        ) { Text(when (phase) {
                            "night" -> "پایان شب و اعلام نتیجه"
                            "day" -> "شروع رأی‌گیری"
                            else -> "پایان رأی‌گیری و اعلام نتیجه"
                        }, color = VoiceText) }
                    }
                    if (actionMessage.isNotBlank()) Text(actionMessage, color = VoiceGold, fontSize = 11.sp)
                }
            }
        }

        if (gameState != null) {
            Surface(
                modifier = Modifier.fillMaxWidth(),
                color = VoiceCard,
                shape = RoundedCornerShape(20.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, VoiceGold.copy(alpha = 0.65f))
            ) {
                Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("نقش محرمانه تو", color = VoiceGold, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                    Text(
                        gameState?.optString("ownRole", "نامشخص") ?: "نامشخص",
                        color = VoiceText, fontSize = 27.sp, fontWeight = FontWeight.ExtraBold
                    )
                    Text(
                        "دور ${gameState?.optInt("round", 1) ?: 1} • مرحله ${if (gameState?.optString("phase") == "night") "شب" else "روز"}",
                        color = VoiceText.copy(alpha = 0.72f), fontSize = 12.sp
                    )
                    Text(
                        "نقش فقط از سرور برای حساب خودت دریافت شده و برای دیگر بازیکنان نمایش داده نمی‌شود.",
                        color = VoiceGold.copy(alpha = 0.82f), fontSize = 10.sp
                    )
                }
            }
        } else if (gameStateError.isNotBlank()) {
            Text(gameStateError, color = Color(0xFFFF8585), fontSize = 12.sp)
        }

        Surface(
            modifier = Modifier.fillMaxWidth(),
            color = VoiceCard,
            shape = RoundedCornerShape(20.dp),
            border = androidx.compose.foundation.BorderStroke(1.dp, VoiceBurgundy.copy(alpha = 0.8f))
        ) {
            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        Modifier.size(10.dp).clip(CircleShape).background(VoiceGold)
                    )
                    Spacer(Modifier.width(8.dp))
                    Text("آماده‌سازی اتاق صوتی", color = VoiceGold, fontWeight = FontWeight.Bold)
                }
                Text(
                    "رابط اتاق و مجوز میکروفون آماده است؛ اما انتقال صدای زنده هنوز به سرویس صوتی و سرور اتاق متصل نشده است.",
                    color = VoiceText.copy(alpha = 0.82f), fontSize = 12.sp, lineHeight = 19.sp
                )
                Text(
                    if (microphonePermission) "مجوز میکروفون: صادر شده" else "مجوز میکروفون: هنوز صادر نشده",
                    color = if (microphonePermission) Color(0xFF8DD6A5) else VoiceText.copy(alpha = 0.7f),
                    fontSize = 12.sp, fontWeight = FontWeight.SemiBold
                )
                Button(
                    onClick = { permissionLauncher.launch(Manifest.permission.RECORD_AUDIO) },
                    enabled = !microphonePermission,
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = VoiceBurgundy),
                    shape = RoundedCornerShape(13.dp)
                ) {
                    Text(if (microphonePermission) "مجوز میکروفون صادر شده" else "دادن اجازه دسترسی به میکروفون", color = VoiceText)
                }
                Text(
                    "صدای بازیکنان تا زمان اتصال سرور صوتی ارسال یا دریافت نمی‌شود.",
                    color = VoiceGold.copy(alpha = 0.9f), fontSize = 10.sp
                )
            }
        }

        Surface(
            modifier = Modifier.fillMaxWidth(),
            color = VoiceCard,
            shape = RoundedCornerShape(20.dp),
            border = androidx.compose.foundation.BorderStroke(1.dp, VoiceGold.copy(alpha = 0.22f))
        ) {
            Column(Modifier.padding(15.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("بازیکنان اتاق", color = VoiceText, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.weight(1f))
                    Text("${room.playerCount} / ${room.capacity}", color = VoiceGold, fontSize = 12.sp)
                }
                if (room.players.isEmpty()) {
                    Text("هنوز بازیکنی در فهرست اتاق ثبت نشده است.", color = VoiceText.copy(alpha = 0.65f), fontSize = 12.sp)
                } else {
                    room.players.forEachIndexed { index, uid ->
                        Row(
                            modifier = Modifier.fillMaxWidth()
                                .clip(RoundedCornerShape(12.dp))
                                .background(Color(0xFFF0EAFE))
                                .padding(horizontal = 12.dp, vertical = 10.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                Modifier.size(34.dp).clip(CircleShape).background(VoiceBurgundy),
                                contentAlignment = Alignment.Center
                            ) {
                                Text("${index + 1}", color = VoiceText, fontWeight = FontWeight.Bold)
                            }
                            Spacer(Modifier.width(10.dp))
                            Column(Modifier.weight(1f)) {
                                Text(
                                    if (uid == room.hostUid) "گرداننده اتاق" else "بازیکن ${index + 1}",
                                    color = VoiceText, fontSize = 12.sp, fontWeight = FontWeight.SemiBold
                                )
                                Text(
                                    if (uid.length > 12) "${uid.take(6)}…${uid.takeLast(4)}" else uid,
                                    color = VoiceText.copy(alpha = 0.48f), fontSize = 9.sp
                                )
                            }
                            if (uid == room.hostUid) {
                                Text("میزبان", color = VoiceGold, fontSize = 10.sp)
                            }
                        }
                    }
                }
            }
        }

        Surface(
            modifier = Modifier.fillMaxWidth(),
            color = VoiceCard,
            shape = RoundedCornerShape(18.dp)
        ) {
            Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("کنترل گرداننده", color = VoiceGold, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                Text(
                    if (isHost) "پس از راه‌اندازی سرویس صوتی، کنترل اجازه صحبت، قطع میکروفون و مدیریت نوبت‌ها در این بخش فعال می‌شود."
                    else "مدیریت نوبت صحبت و میکروفون‌ها پس از اتصال سرویس صوتی توسط گرداننده انجام می‌شود.",
                    color = VoiceText.copy(alpha = 0.72f), fontSize = 11.sp, lineHeight = 18.sp
                )
            }
        }

        OutlinedButton(onClick = onBack, modifier = Modifier.fillMaxWidth()) {
            Text("بازگشت به فهرست اتاق‌ها", color = VoiceGold)
        }
    }
}
