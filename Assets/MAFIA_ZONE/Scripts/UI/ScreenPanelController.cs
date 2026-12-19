using UnityEngine;

namespace MafiaZone.UI
{
    /// <summary>CanvasGroup visibility helper. Keeps the object active so it can always be shown again.</summary>
    [RequireComponent(typeof(CanvasGroup))]
    public sealed class ScreenPanelController : MonoBehaviour
    {
        [SerializeField] private bool visibleOnStart;
        [SerializeField] private bool disableRaycastsWhenHidden = true;
        private CanvasGroup group;

        private void Awake()
        {
            group = GetComponent<CanvasGroup>();
            SetVisible(visibleOnStart);
        }

        public void SetVisible(bool visible)
        {
            if (group == null) group = GetComponent<CanvasGroup>();
            group.alpha = visible ? 1f : 0f;
            group.interactable = visible;
            group.blocksRaycasts = visible || !disableRaycastsWhenHidden;
        }
    }
}
