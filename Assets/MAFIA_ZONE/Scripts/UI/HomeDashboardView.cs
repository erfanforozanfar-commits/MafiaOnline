using UnityEngine;
using UnityEngine.UI;
using MafiaZone.Core;

namespace MafiaZone.UI
{
    public sealed class HomeDashboardView : MonoBehaviour
    {
        [SerializeField] private Text playerNameText;
        [SerializeField] private Text levelText;
        [SerializeField] private Text coinBalanceText;
        [SerializeField] private Button quickPlayButton;
        [SerializeField] private AppNavigationController navigation;

        private void OnEnable()
        {
            AppRuntimeState.ProfileChanged += Refresh;
            Refresh(AppRuntimeState.CurrentProfile);
        }

        private void OnDisable()
        {
            AppRuntimeState.ProfileChanged -= Refresh;
        }

        private void Refresh(PlayerProfileData profile)
        {
            if (profile == null) return;
            if (playerNameText != null) playerNameText.text = profile.displayName;
            if (levelText != null) levelText.text = "LEVEL " + profile.level;
            if (coinBalanceText != null) coinBalanceText.text = profile.coins.ToString("N0");
        }

        public void OpenRooms()
        {
            if (navigation != null) navigation.Show(AppSection.GameRooms);
        }
    }
}
