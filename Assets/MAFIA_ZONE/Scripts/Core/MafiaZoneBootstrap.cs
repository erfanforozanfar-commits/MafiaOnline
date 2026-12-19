using UnityEngine;

namespace MafiaZone.Core
{
    /// <summary>Persistent application entry point. Place once in the first scene.</summary>
    public sealed class MafiaZoneBootstrap : MonoBehaviour
    {
        public static MafiaZoneBootstrap Instance { get; private set; }

        [SerializeField] private string productName = "MAFIA ZONE";
        [SerializeField, Range(30, 120)] private int targetFrameRate = 60;

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
            DontDestroyOnLoad(gameObject);
            Application.targetFrameRate = targetFrameRate;
            Screen.sleepTimeout = SleepTimeout.SystemSetting;
            Application.runInBackground = true;
            AppRuntimeState.LoadLocalProfile();
            Debug.Log(productName + " initialized.");
        }

        private void OnDestroy()
        {
            if (Instance == this)
                Instance = null;
        }
    }
}