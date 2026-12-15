package com.example.mafiaonline.realtime

/**
 * Transport-neutral contract for a future authenticated realtime service.
 * Implementations must validate authorization and game transitions on the server.
 */
sealed interface RealtimeEvent {
    data class RoomSnapshot(val roomId: String, val revision: Long, val payload: String) : RealtimeEvent
    data class PlayerPresence(val roomId: String, val playerId: String, val connected: Boolean) : RealtimeEvent
    data class GameSnapshot(val roomId: String, val revision: Long, val payload: String) : RealtimeEvent
    data class ChatMessage(val roomId: String, val messageId: String, val senderId: String, val text: String) : RealtimeEvent
    data class Failure(val message: String, val recoverable: Boolean) : RealtimeEvent
}

interface RealtimeGameTransport {
    val isConnected: Boolean
    suspend fun connect(accessToken: String)
    suspend fun joinRoom(roomId: String)
    suspend fun sendCommand(roomId: String, commandJson: String)
    fun observeEvents(listener: (RealtimeEvent) -> Unit): AutoCloseable
    suspend fun disconnect()
}
