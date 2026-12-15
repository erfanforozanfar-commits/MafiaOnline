package com.example.mafiaonline.game

import kotlin.random.Random

/**
 * Pure Kotlin rules engine for Mafia Online.
 * It contains no UI or network code, so it can be tested independently and later
 * driven by a realtime backend.
 */

enum class Team { TOWN, MAFIA }
enum class Role(val team: Team, val nightAction: NightActionType?) {
    CITIZEN(Team.TOWN, null),
    DETECTIVE(Team.TOWN, NightActionType.INVESTIGATE),
    DOCTOR(Team.TOWN, NightActionType.PROTECT),
    MAFIA(Team.MAFIA, NightActionType.MAFIA_CHOICE)
}
enum class NightActionType { MAFIA_CHOICE, PROTECT, INVESTIGATE }
enum class RoomStatus { WAITING, IN_GAME, FINISHED }
enum class GamePhase { NIGHT_ACTIONS, DAY_DISCUSSION, DAY_VOTING, FINISHED }

data class RoomSettings(
    val maxPlayers: Int = 10,
    val scenarioName: String = "کلاسیک",
    val isPrivate: Boolean = false
) {
    init { require(maxPlayers in 5..16) { "ظرفیت اتاق باید بین ۵ تا ۱۶ نفر باشد." } }
}

data class RoomPlayer(
    val id: String,
    val nickname: String,
    val isHost: Boolean = false,
    val isReady: Boolean = false,
    val isConnected: Boolean = true,
    val seat: Int,
    val role: Role? = null,
    val isActive: Boolean = true
)

data class MafiaRoom(
    val id: String,
    val title: String,
    val hostId: String,
    val settings: RoomSettings,
    val players: List<RoomPlayer>,
    val status: RoomStatus = RoomStatus.WAITING,
    val game: MafiaGame? = null
)

data class NightAction(
    val actorId: String,
    val type: NightActionType,
    val targetId: String
)

data class MafiaGame(
    val roomId: String,
    val round: Int = 1,
    val phase: GamePhase = GamePhase.NIGHT_ACTIONS,
    val players: List<RoomPlayer>,
    val nightActions: Map<String, NightAction> = emptyMap(),
    val votes: Map<String, String> = emptyMap(),
    val lastNightMessage: String = "",
    val winner: Team? = null
)

data class InvestigationResult(val targetId: String, val isMafia: Boolean)
data class NightResolution(
    val game: MafiaGame,
    val investigation: InvestigationResult?,
    val eliminatedPlayerId: String?
)

object MafiaGameEngine {
    fun createRoom(
        roomId: String,
        title: String,
        hostId: String,
        hostNickname: String,
        settings: RoomSettings = RoomSettings()
    ): MafiaRoom {
        require(roomId.isNotBlank() && hostId.isNotBlank()) { "شناسه اتاق و میزبان الزامی است." }
        require(title.isNotBlank()) { "نام اتاق را وارد کنید." }
        val host = RoomPlayer(hostId, hostNickname.ifBlank { "میزبان" }, isHost = true, isReady = true, seat = 1)
        return MafiaRoom(roomId, title.trim(), hostId, settings, listOf(host))
    }

    fun joinRoom(room: MafiaRoom, playerId: String, nickname: String): MafiaRoom {
        require(room.status == RoomStatus.WAITING) { "بازی این اتاق شروع شده است." }
        require(playerId.isNotBlank() && nickname.isNotBlank()) { "شناسه و نام بازیکن الزامی است." }
        require(room.players.none { it.id == playerId }) { "این بازیکن از قبل در اتاق است." }
        require(room.players.size < room.settings.maxPlayers) { "ظرفیت اتاق تکمیل است." }
        val nextSeat = (room.players.maxOfOrNull { it.seat } ?: 0) + 1
        return room.copy(players = room.players + RoomPlayer(playerId, nickname.trim(), seat = nextSeat))
    }

    fun setReady(room: MafiaRoom, playerId: String, ready: Boolean): MafiaRoom {
        require(room.status == RoomStatus.WAITING) { "اتاق در حال بازی است." }
        require(room.players.any { it.id == playerId }) { "بازیکن در اتاق نیست." }
        return room.copy(players = room.players.map {
            if (it.id == playerId && !it.isHost) it.copy(isReady = ready) else it
        })
    }

    fun leaveRoom(room: MafiaRoom, playerId: String): MafiaRoom {
        require(room.status == RoomStatus.WAITING) { "خروج از اتاق پس از شروع بازی باید از مسیر پایان/قطع اتصال مدیریت شود." }
        require(room.players.any { it.id == playerId }) { "بازیکن در اتاق نیست." }
        val remaining = room.players.filterNot { it.id == playerId }
        if (remaining.isEmpty()) return room.copy(players = emptyList(), status = RoomStatus.FINISHED)
        val newHostId = if (room.hostId == playerId) remaining.first().id else room.hostId
        val updated = remaining.map { it.copy(isHost = it.id == newHostId) }
        return room.copy(hostId = newHostId, players = updated)
    }

    fun startGame(room: MafiaRoom, requesterId: String, random: Random = Random.Default): MafiaRoom {
        require(requesterId == room.hostId) { "فقط میزبان می‌تواند بازی را شروع کند." }
        require(room.status == RoomStatus.WAITING) { "بازی قبلاً شروع شده است." }
        require(room.players.size in 5..room.settings.maxPlayers) { "برای شروع حداقل ۵ بازیکن لازم است." }
        require(room.players.all { it.isReady }) { "همه بازیکنان باید آماده باشند." }

        val mafiaCount = (room.players.size / 3).coerceAtLeast(1)
        val roles = buildList {
            repeat(mafiaCount) { add(Role.MAFIA) }
            add(Role.DETECTIVE)
            add(Role.DOCTOR)
            repeat(room.players.size - size) { add(Role.CITIZEN) }
        }.shuffled(random)

        val assigned = room.players.mapIndexed { index, player -> player.copy(role = roles[index], isActive = true) }
        val game = MafiaGame(room.id, players = assigned)
        return room.copy(players = assigned, status = RoomStatus.IN_GAME, game = game)
    }

    fun submitNightAction(game: MafiaGame, action: NightAction): MafiaGame {
        require(game.phase == GamePhase.NIGHT_ACTIONS) { "در این مرحله اقدام شبانه پذیرفته نمی‌شود." }
        val actor = game.players.firstOrNull { it.id == action.actorId && it.isActive }
            ?: throw IllegalArgumentException("بازیکن فعال پیدا نشد.")
        val target = game.players.firstOrNull { it.id == action.targetId && it.isActive }
            ?: throw IllegalArgumentException("هدف انتخاب‌شده معتبر نیست.")
        require(actor.id != target.id) { "بازیکن نمی‌تواند خودش را انتخاب کند." }
        require(actor.role?.nightAction == action.type) { "این نقش اجازه این اقدام را ندارد." }
        return game.copy(nightActions = game.nightActions + (actor.id to action))
    }

    fun resolveNight(game: MafiaGame): NightResolution {
        require(game.phase == GamePhase.NIGHT_ACTIONS) { "مرحله شب فعال نیست." }
        val active = game.players.filter { it.isActive }
        val mafiaChoices = game.nightActions.values.filter { it.type == NightActionType.MAFIA_CHOICE }
        val selected = mafiaChoices.groupingBy { it.targetId }.eachCount()
            .entries.sortedWith(compareByDescending<Map.Entry<String, Int>> { it.value }.thenBy { it.key })
            .firstOrNull()?.key
        val protectedId = game.nightActions.values.firstOrNull { it.type == NightActionType.PROTECT }?.targetId
        val eliminated = selected?.takeIf { it != protectedId }
        val updatedPlayers = if (eliminated == null) active else active.map {
            if (it.id == eliminated) it.copy(isActive = false) else it
        }
        val investigatorAction = game.nightActions.values.firstOrNull { it.type == NightActionType.INVESTIGATE }
        val investigation = investigatorAction?.let { action ->
            val target = active.firstOrNull { it.id == action.targetId }
            target?.let { InvestigationResult(it.id, it.role?.team == Team.MAFIA) }
        }
        val winner = calculateWinner(updatedPlayers)
        val next = game.copy(
            players = updatedPlayers,
            phase = if (winner == null) GamePhase.DAY_DISCUSSION else GamePhase.FINISHED,
            nightActions = emptyMap(),
            votes = emptyMap(),
            round = game.round,
            lastNightMessage = if (eliminated == null) "شب بدون حذف بازیکن به پایان رسید." else "یک بازیکن از ادامه بازی خارج شد.",
            winner = winner
        )
        return NightResolution(next, investigation, eliminated)
    }

    fun openVoting(game: MafiaGame): MafiaGame {
        require(game.phase == GamePhase.DAY_DISCUSSION) { "مرحله گفت‌وگو فعال نیست." }
        return game.copy(phase = GamePhase.DAY_VOTING, votes = emptyMap())
    }

    fun castVote(game: MafiaGame, voterId: String, targetId: String): MafiaGame {
        require(game.phase == GamePhase.DAY_VOTING) { "رأی‌گیری فعال نیست." }
        require(game.players.any { it.id == voterId && it.isActive }) { "رأی‌دهنده فعال نیست." }
        require(game.players.any { it.id == targetId && it.isActive }) { "گزینه انتخاب‌شده معتبر نیست." }
        require(voterId != targetId) { "امکان رأی دادن به خودتان وجود ندارد." }
        return game.copy(votes = game.votes + (voterId to targetId))
    }

    fun resolveVoting(game: MafiaGame): MafiaGame {
        require(game.phase == GamePhase.DAY_VOTING) { "مرحله رأی‌گیری فعال نیست." }
        val active = game.players.filter { it.isActive }
        require(game.votes.keys.containsAll(active.map { it.id }) || game.votes.size == active.size) {
            "تا ثبت رأی همه بازیکنان فعال نمی‌توان رأی‌گیری را نهایی کرد."
        }
        val top = game.votes.values.groupingBy { it }.eachCount()
            .entries.sortedWith(compareByDescending<Map.Entry<String, Int>> { it.value }.thenBy { it.key })
        val winnerEntry = top.firstOrNull()
        val tied = winnerEntry != null && top.getOrNull(1)?.value == winnerEntry.value
        val eliminated = winnerEntry?.key?.takeUnless { tied }
        val updatedPlayers = if (eliminated == null) active else active.map {
            if (it.id == eliminated) it.copy(isActive = false) else it
        }
        val winner = calculateWinner(updatedPlayers)
        return game.copy(
            players = updatedPlayers,
            phase = if (winner == null) GamePhase.NIGHT_ACTIONS else GamePhase.FINISHED,
            round = if (winner == null) game.round + 1 else game.round,
            votes = emptyMap(),
            winner = winner
        )
    }

    private fun calculateWinner(players: List<RoomPlayer>): Team? {
        val mafia = players.count { it.isActive && it.role?.team == Team.MAFIA }
        val town = players.count { it.isActive && it.role?.team == Team.TOWN }
        return when {
            mafia == 0 -> Team.TOWN
            mafia >= town -> Team.MAFIA
            else -> null
        }
    }
}
