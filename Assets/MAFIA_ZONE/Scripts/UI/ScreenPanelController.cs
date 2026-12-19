using UnityEngine;
using UnityEngine.UI;

namespace MafiaZone.UI
{
    /// <summary>Reusable screen panel visibility and CanvasGroup interaction helper.</summary>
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
            gameObject.SetActive(visible);
        }
    }
}
