using UnityEngine;

namespace MafiaZone.Core
{
    [CreateAssetMenu(fileName = "MafiaZoneSettings", menuName = "MAFIA ZONE/App Settings")]
    public sealed class MafiaZoneSettings : ScriptableObject
    {
        [Header("Application")]
        public string productName = "MAFIA ZONE";
        [Min(1)] public int maxRoomPlayers = 20;
        [Min(30)] public int targetFrameRate = 60;

        [Header("Visual direction")]
        public bool useTwoPointFiveDForMenus = true;
        public bool useTwoDForGameRooms = true;

        [Header("Scenes")]
        public string mainMenuScene = "MainMenu";
        public string gameRoomScene = "GameRoom";
        public string offlineStoryScene = "OfflineStory";
    }
}
