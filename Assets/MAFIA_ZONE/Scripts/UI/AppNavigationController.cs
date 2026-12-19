using System;
using UnityEngine;
using UnityEngine.UI;
using MafiaZone.Core;

namespace MafiaZone.UI
{
    /// <summary>
    /// Connects the main navigation buttons to their matching screen panels.
    /// Assign panels and buttons in the Unity Inspector.
    /// </summary>
    public sealed class AppNavigationController : MonoBehaviour
    {
        [Serializable]
        private struct SectionPanel
        {
            public AppSection section;
            public GameObject panel;
        }

        [SerializeField] private SectionPanel[] panels;
        [SerializeField] private Button homeButton;
        [SerializeField] private Button roomsButton;
        [SerializeField] private Button shopButton;
        [SerializeField] private Button messengerButton;
        [SerializeField] private Button profileButton;
        [SerializeField] private Button offlineStoryButton;

        public AppSection CurrentSection { get; private set; }

        private void Awake()
        {
            Bind(homeButton, AppSection.Home);
            Bind(roomsButton, AppSection.GameRooms);
            Bind(shopButton, AppSection.Shop);
            Bind(messengerButton, AppSection.Messenger);
            Bind(profileButton, AppSection.Profile);
            Bind(offlineStoryButton, AppSection.OfflineStory);
            Show(AppSection.Home);
        }

        private void OnDestroy()
        {
            Unbind(homeButton);
            Unbind(roomsButton);
            Unbind(shopButton);
            Unbind(messengerButton);
            Unbind(profileButton);
            Unbind(offlineStoryButton);
        }

        private void Bind(Button button, AppSection section)
        {
            if (button != null)
                button.onClick.AddListener(() => Show(section));
        }

        private void Unbind(Button button)
        {
            if (button != null)
                button.onClick.RemoveAllListeners();
        }

        public void Show(AppSection section)
        {
            CurrentSection = section;
            if (panels == null) return;

            foreach (SectionPanel item in panels)
            {
                if (item.panel != null)
                    item.panel.SetActive(item.section == section);
            }
        }
    }
}
