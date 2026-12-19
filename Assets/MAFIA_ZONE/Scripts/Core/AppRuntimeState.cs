using System;

namespace MafiaZone.Core
{
    public static class AppRuntimeState
    {
        public static PlayerProfileData CurrentProfile { get; private set; }
        public static event Action<PlayerProfileData> ProfileChanged;

        public static void SetProfile(PlayerProfileData profile)
        {
            CurrentProfile = profile;
            ProfileChanged?.Invoke(CurrentProfile);
        }

        public static void LoadLocalProfile()
        {
            SetProfile(LocalProfileRepository.LoadOrCreate());
        }

        public static void SaveCurrentProfile()
        {
            if (CurrentProfile != null)
                LocalProfileRepository.Save(CurrentProfile);
        }

        public static void ClearLocalProfile()
        {
            LocalProfileRepository.Clear();
            SetProfile(null);
        }
    }
}
