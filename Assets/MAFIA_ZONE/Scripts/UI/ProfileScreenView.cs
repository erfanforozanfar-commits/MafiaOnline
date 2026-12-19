using UnityEngine;
using UnityEngine.UI;
using MafiaZone.Core;

namespace MafiaZone.UI
{
    public sealed class ProfileScreenView : MonoBehaviour
    {
        [SerializeField] private Text displayNameText;
        [SerializeField] private Text userIdText;
        [SerializeField] private Text levelText;
        [SerializeField] private Text experienceText;
        [SerializeField] private Text coinsText;
        [SerializeField] private Image avatarImage;

        private void OnEnable()
        {
            AppRuntimeState.ProfileChanged += Refresh;
            Refresh(AppRuntimeState.CurrentProfile);
        }

        private void OnDisable()
        {
            AppRuntimeState.ProfileChanged -= Refresh;
        }

        public void Refresh(PlayerProfileData profile)
        {
            if (profile == null) return;
            if (displayNameText != null) displayNameText.text = profile.displayName;
            if (userIdText != null) userIdText.text = profile.userId;
            if (levelText != null) levelText.text = "LEVEL " + profile.level;
            if (experienceText != null) experienceText.text = profile.experience.ToString("N0") + " XP";
            if (coinsText != null) coinsText.text = profile.coins.ToString("N0");
            if (avatarImage != null) avatarImage.sprite = profile.avatar;
        }
    }
}
