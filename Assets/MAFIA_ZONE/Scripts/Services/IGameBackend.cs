using System;
using System.Collections.Generic;
using MafiaZone.Core;

namespace MafiaZone.Services
{
    /// <summary>
    /// Contract for a future authenticated online backend.
    /// This interface does not itself connect to a server.
    /// </summary>
    public interface IGameBackend
    {
        void LoadProfile(string userId, Action<PlayerProfileData> onSuccess, Action<string> onError);
        void ListRooms(Action<IReadOnlyList<RoomSummary>> onSuccess, Action<string> onError);
    }

    [Serializable]
    public sealed class RoomSummary
    {
        public string roomId;
        public string title;
        public int currentPlayers;
        public int capacity = 20;
        public bool isPrivate;
    }
}
