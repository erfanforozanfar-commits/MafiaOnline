using System;
using UnityEngine;

namespace MafiaOnline.App
{
    public sealed class ScreenRouter : MonoBehaviour
    {
        public AppScreen CurrentScreen { get; private set; } = AppScreen.Home;
        public event Action<AppScreen> ScreenChanged;

        public void NavigateTo(AppScreen screen)
        {
            if (CurrentScreen == screen) return;

            CurrentScreen = screen;
            ScreenChanged?.Invoke(screen);
        }
    }
}
