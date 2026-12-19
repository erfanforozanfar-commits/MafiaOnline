using System;
using UnityEngine;
using UnityEngine.Events;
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

        private UnityAction homeAction;
        private UnityAction roomsAction;
        private UnityAction shopAction;
        private UnityAction messengerAction;
        private UnityAction profileAction;
        private UnityAction storyAction;

        public AppSection CurrentSection { get; private set; }

        private void Awake()
        {
            homeAction = () => Show(AppSection.Home);
            roomsAction = () => Show(AppSection.GameRooms);
            shopAction = () => Show(AppSection.Shop);
            messengerAction = () => Show(AppSection.Messenger);
            profileAction = () => Show(AppSection.Profile);
            storyAction = () => Show(AppSection.OfflineStory);

            Bind(homeButton, homeAction);
            Bind(roomsButton, roomsAction);
            Bind(shopButton, shopAction);
            Bind(messengerButton, messengerAction);
            Bind(profileButton, profileAction);
            Bind(offlineStoryButton, storyAction);
            Show(AppSection.Home);
        }

        private void OnDestroy()
        {
            Unbind(homeButton, homeAction);
            Unbind(roomsButton, roomsAction);
            Unbind(shopButton, shopAction);
            Unbind(messengerButton, messengerAction);
            Unbind(profileButton, profileAction);
            Unbind(offlineStoryButton, storyAction);
        }

        private static void Bind(Button button, UnityAction action)
        {
            if (button != null && action != null)
                button.onClick.AddListener(action);
        }

        private static void Unbind(Button button, UnityAction action)
        {
            if (button != null && action != null)
                button.onClick.RemoveListener(action);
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
