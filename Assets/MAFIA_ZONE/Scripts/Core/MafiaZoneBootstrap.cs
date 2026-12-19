using UnityEngine;

namespace MafiaZone.Core
{
    /// <summary>
    /// Initial Unity entry point for MAFIA ZONE.
    /// Attach this component to a GameObject in the first scene.
    /// </summary>
    public sealed class MafiaZoneBootstrap : MonoBehaviour
    {
        [SerializeField] private string productName = "MAFIA ZONE";

        private void Awake()
        {
            Application.targetFrameRate = 60;
            Screen.sleepTimeout = SleepTimeout.SystemSetting;
            Debug.Log($"{productName} Unity client initialized.");
        }
    }
}
