using UnityEngine;
using UnityEngine.UI;

namespace MafiaZone.UI
{
    /// <summary>
    /// Creates a simple 2D profile panel. Place the supplied logo image at
    /// Assets/Resources/MafiaZoneProfileAvatar.png so Resources.Load can find it.
    /// Attach this component to an active GameObject in the profile scene.
    /// </summary>
    public sealed class ProfileScreen : MonoBehaviour
    {
        [SerializeField] private string displayName = "Player";
        [SerializeField] private string playerId = "MZ-000001";

        private void Start()
        {
            BuildProfile();
        }

        private void BuildProfile()
        {
            var canvasObject = new GameObject("ProfileCanvas",
                typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            var canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;

            var scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1080, 1920);
            scaler.matchWidthOrHeight = 0.5f;

            var background = CreateRect("Background", canvas.transform,
                new Vector2(0, 0), new Vector2(1, 1));
            background.GetComponent<Image>().color = new Color(0.035f, 0.025f, 0.045f, 1f);

            var header = CreateText("Brand", background.transform, "MAFIA ZONE",
                58, FontStyle.Bold, new Color(0.92f, 0.08f, 0.12f),
                new Vector2(0.08f, 0.82f), new Vector2(0.92f, 0.94f));
            header.alignment = TextAnchor.MiddleCenter;

            var avatarObject = CreateRect("ProfileAvatar", background.transform,
                new Vector2(0.32f, 0.55f), new Vector2(0.68f, 0.78f));
            var avatar = avatarObject.GetComponent<Image>();
            avatar.color = new Color(0.16f, 0.12f, 0.16f, 1f);
            var logo = Resources.Load<Sprite>("MafiaZoneProfileAvatar");
            if (logo != null)
            {
                avatar.sprite = logo;
                avatar.preserveAspect = true;
            }

            var name = CreateText("DisplayName", background.transform, displayName,
                48, FontStyle.Bold, Color.white,
                new Vector2(0.1f, 0.43f), new Vector2(0.9f, 0.52f));
            name.alignment = TextAnchor.MiddleCenter;

            var id = CreateText("PlayerId", background.transform, "ID: " + playerId,
                30, FontStyle.Normal, new Color(0.72f, 0.68f, 0.74f),
                new Vector2(0.1f, 0.36f), new Vector2(0.9f, 0.43f));
            id.alignment = TextAnchor.MiddleCenter;

            var note = CreateText("AvatarHint", background.transform,
                logo == null ? "Add MafiaZoneProfileAvatar.png to Assets/Resources" : "PLAYER PROFILE",
                22, FontStyle.Normal, new Color(0.9f, 0.2f, 0.22f),
                new Vector2(0.06f, 0.22f), new Vector2(0.94f, 0.31f));
            note.alignment = TextAnchor.MiddleCenter;
        }

        private static RectTransform CreateRect(string objectName, Transform parent,
            Vector2 anchorMin, Vector2 anchorMax)
        {
            var go = new GameObject(objectName, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchorMin;
            rect.anchorMax = anchorMax;
            rect.offsetMin = Vector2.zero;
            rect.offsetMax = Vector2.zero;
            return rect;
        }

        private static Text CreateText(string objectName, Transform parent, string value,
            int size, FontStyle style, Color color, Vector2 anchorMin, Vector2 anchorMax)
        {
            var go = new GameObject(objectName, typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent, false);
            var rect = go.GetComponent<RectTransform>();
            rect.anchorMin = anchorMin;
            rect.anchorMax = anchorMax;
            rect.offsetMin = Vector2.zero;
            rect.offsetMax = Vector2.zero;

            var text = go.GetComponent<Text>();
            text.text = value;
            text.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
            text.fontSize = size;
            text.fontStyle = style;
            text.color = color;
            text.alignment = TextAnchor.MiddleCenter;
            text.horizontalOverflow = HorizontalWrapMode.Wrap;
            text.verticalOverflow = VerticalWrapMode.Overflow;
            return text;
        }
    }
}