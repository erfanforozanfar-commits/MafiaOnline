using System.Collections;
using UnityEngine;

namespace MafiaZone.UI
{
    /// <summary>Small reusable unscaled-time transitions for menu panels.</summary>
    [RequireComponent(typeof(CanvasGroup))]
    public sealed class UIAnimationDriver : MonoBehaviour
    {
        [SerializeField, Min(0.01f)] private float transitionDuration = 0.22f;
        [SerializeField] private AnimationCurve easing = AnimationCurve.EaseInOut(0f, 0f, 1f, 1f);
        private CanvasGroup canvasGroup;
        private Coroutine runningTransition;

        private void Awake()
        {
            canvasGroup = GetComponent<CanvasGroup>();
        }

        public void FadeTo(float targetAlpha)
        {
            if (canvasGroup == null) canvasGroup = GetComponent<CanvasGroup>();
            targetAlpha = Mathf.Clamp01(targetAlpha);
            if (runningTransition != null) StopCoroutine(runningTransition);
            runningTransition = StartCoroutine(FadeRoutine(targetAlpha));
        }

        private IEnumerator FadeRoutine(float targetAlpha)
        {
            float startAlpha = canvasGroup.alpha;
            float elapsed = 0f;
            while (elapsed < transitionDuration)
            {
                elapsed += Time.unscaledDeltaTime;
                float t = Mathf.Clamp01(elapsed / transitionDuration);
                canvasGroup.alpha = Mathf.Lerp(startAlpha, targetAlpha, easing.Evaluate(t));
                yield return null;
            }

            canvasGroup.alpha = targetAlpha;
            canvasGroup.interactable = targetAlpha >= 0.98f;
            canvasGroup.blocksRaycasts = targetAlpha >= 0.98f;
            runningTransition = null;
        }
    }
}
