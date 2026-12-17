using UnityEngine;

namespace MafiaOnline.App
{
    public sealed class AppBootstrap : MonoBehaviour
    {
        [SerializeField] private ScreenRouter screenRouter;

        private void Awake()
        {
            if (screenRouter == null)
                screenRouter = GetComponent<ScreenRouter>();

            if (screenRouter == null)
                screenRouter = gameObject.AddComponent<ScreenRouter>();

            Application.targetFrameRate = 60;
            Screen.sleepTimeout = SleepTimeout.SystemSetting;
        }
    }
}
