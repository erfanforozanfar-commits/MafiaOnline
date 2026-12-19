using System;
using UnityEngine;

namespace MafiaZone.Core
{
    [Serializable]
    public sealed class PlayerProfileData
    {
        public string userId;
        public string displayName = "Player";
        public int level = 1;
        public int coins;
        public int experience;
        public Sprite avatar;

        public PlayerProfileData() { }

        public PlayerProfileData(string id, string name)
        {
            userId = id;
            displayName = string.IsNullOrWhiteSpace(name) ? "Player" : name;
        }
    }
}
