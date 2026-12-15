package com.example.mafiaonline.game

import org.junit.Assert.*
import org.junit.Test
import kotlin.random.Random

class MafiaGameEngineTest {
    @Test fun roomHostCanCreateAndPlayersCanJoin() {
        var room = MafiaGameEngine.createRoom("r1", "اتاق آزمایشی", "p1", "میزبان")
        for (i in 2..5) room = MafiaGameEngine.joinRoom(room, "p$i", "بازیکن $i")
        assertEquals(5, room.players.size)
        assertEquals("p1", room.hostId)
    }

    @Test fun onlyHostCanStartAndAllPlayersMustBeReady() {
        var room = MafiaGameEngine.createRoom("r1", "اتاق", "p1", "میزبان")
        for (i in 2..5) room = MafiaGameEngine.joinRoom(room, "p$i", "بازیکن $i")
        for (i in 2..5) room = MafiaGameEngine.setReady(room, "p$i", true)
        val started = MafiaGameEngine.startGame(room, "p1", Random(7))
        assertEquals(RoomStatus.IN_GAME, started.status)
        assertEquals(5, started.players.size)
        assertEquals(1, started.players.count { it.role == Role.MAFIA })
        assertEquals(1, started.players.count { it.role == Role.DETECTIVE })
        assertEquals(1, started.players.count { it.role == Role.DOCTOR })
    }

    @Test fun roomRejectsDuplicatePlayer() {
        val room = MafiaGameEngine.createRoom("r1", "اتاق", "p1", "میزبان")
        try {
            MafiaGameEngine.joinRoom(room, "p1", "میزبان")
            fail("duplicate player should be rejected")
        } catch (_: IllegalArgumentException) {
            assertTrue(true)
        }
    }
}
