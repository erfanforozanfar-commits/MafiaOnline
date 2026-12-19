using UnityEngine;

namespace MafiaZone.UI
{
    /// <summary>Subtle pointer-driven layered movement for a 2.5D menu background.</summary>
    public sealed class DepthLayerParallax : MonoBehaviour
    {
        [System.Serializable]
        private sealed class Layer
        {
            public RectTransform target;
            [Range(0f, 30f)] public float movementPixels = 8f;
        }

        [SerializeField] private Layer[] layers;
        [SerializeField, Range(0.1f, 10f)] private float smoothing = 3f;
        private Vector2[] origins;

        private void Awake()
        {
            if (layers == null) return;
            origins = new Vector2[layers.Length];
            for (int i = 0; i < layers.Length; i++)
                if (layers[i] != null && layers[i].target != null)
                    origins[i] = layers[i].target.anchoredPosition;
        }

        private void Update()
        {
            if (layers == null || origins == null) return;
            Vector2 pointer = new Vector2(
                (Input.mousePosition.x / Mathf.Max(1f, Screen.width) - 0.5f) * 2f,
                (Input.mousePosition.y / Mathf.Max(1f, Screen.height) - 0.5f) * 2f);

            for (int i = 0; i < layers.Length; i++)
            {
                Layer layer = layers[i];
                if (layer == null || layer.target == null) continue;
                Vector2 destination = origins[i] + pointer * layer.movementPixels;
                layer.target.anchoredPosition = Vector2.Lerp(
                    layer.target.anchoredPosition, destination, Time.unscaledDeltaTime * smoothing);
            }
        }
    }
}
