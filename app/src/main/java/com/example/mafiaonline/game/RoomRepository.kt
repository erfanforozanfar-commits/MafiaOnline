package com.example.mafiaonline.game

/**
 * Storage boundary for rooms. The in-memory implementation is for local UI
 * development only; production multiplayer must use an authenticated realtime backend.
 */
interface RoomRepository {
    fun getRoom(roomId: String): MafiaRoom?
    fun saveRoom(room: MafiaRoom)
    fun removeRoom(roomId: String)
    fun listWaitingRooms(): List<MafiaRoom>
}

class InMemoryRoomRepository : RoomRepository {
    private val rooms = linkedMapOf<String, MafiaRoom>()

    @Synchronized
    override fun getRoom(roomId: String): MafiaRoom? = rooms[roomId]

    @Synchronized
    override fun saveRoom(room: MafiaRoom) {
        rooms[room.id] = room
    }

    @Synchronized
    override fun removeRoom(roomId: String) {
        rooms.remove(roomId)
    }

    @Synchronized
    override fun listWaitingRooms(): List<MafiaRoom> =
        rooms.values.filter { it.status == RoomStatus.WAITING }.sortedBy { it.title }
}
