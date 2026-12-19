using UnityEngine;

namespace MafiaZone.Core
{
    /// <summary>Local-only profile cache. This is not an account or cloud save system.</summary>
    public static class LocalProfileRepository
    {
        private const string StorageKey = "mafia_zone.local_profile.v1";

        [System.Serializable]
        private sealed class StoredProfile
        {
            public string userId;
            public string displayName;
            public int level;
            public int coins;
            public int experience;
        }

        public static PlayerProfileData LoadOrCreate()
        {
            string json = PlayerPrefs.GetString(StorageKey, string.Empty);
            if (string.IsNullOrEmpty(json))
            {
                var fresh = new PlayerProfileData(
                    "LOCAL-" + System.Guid.NewGuid().ToString("N").Substring(0, 8), "Player");
                Save(fresh);
                return fresh;
            }

            StoredProfile stored = JsonUtility.FromJson<StoredProfile>(json);
            if (stored == null)
                return new PlayerProfileData("LOCAL-PLAYER", "Player");

            return new PlayerProfileData(stored.userId, stored.displayName)
            {
                level = Mathf.Max(1, stored.level),
                coins = Mathf.Max(0, stored.coins),
                experience = Mathf.Max(0, stored.experience)
            };
        }

        public static void Save(PlayerProfileData profile)
        {
            if (profile == null) return;
            var stored = new StoredProfile
            {
                userId = profile.userId,
                displayName = profile.displayName,
                level = Mathf.Max(1, profile.level),
                coins = Mathf.Max(0, profile.coins),
                experience = Mathf.Max(0, profile.experience)
            };
            PlayerPrefs.SetString(StorageKey, JsonUtility.ToJson(stored));
            PlayerPrefs.Save();
        }

        public static void Clear()
        {
            PlayerPrefs.DeleteKey(StorageKey);
            PlayerPrefs.Save();
        }
    }
}
