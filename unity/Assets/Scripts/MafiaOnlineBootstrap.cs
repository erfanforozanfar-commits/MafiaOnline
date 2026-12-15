using UnityEngine;
using UnityEngine.UI;

public class MafiaOnlineBootstrap : MonoBehaviour
{
    private void Start()
    {
        var canvasObject = new GameObject("MafiaOnlineCanvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
        var canvas = canvasObject.GetComponent<Canvas>();
        canvas.renderMode = RenderMode.ScreenSpaceOverlay;

        var scaler = canvasObject.GetComponent<CanvasScaler>();
        scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution = new Vector2(1080, 1920);

        var background = new GameObject("Background", typeof(Image));
        background.transform.SetParent(canvasObject.transform, false);
        var bgRect = background.GetComponent<RectTransform>();
        bgRect.anchorMin = Vector2.zero;
        bgRect.anchorMax = Vector2.one;
        bgRect.offsetMin = Vector2.zero;
        bgRect.offsetMax = Vector2.zero;
        background.GetComponent<Image>().color = new Color(0.035f, 0.025f, 0.07f, 1f);

        var titleObject = new GameObject("Title", typeof(Text));
        titleObject.transform.SetParent(canvasObject.transform, false);
        var titleRect = titleObject.GetComponent<RectTransform>();
        titleRect.anchorMin = new Vector2(0.08f, 0.70f);
        titleRect.anchorMax = new Vector2(0.92f, 0.84f);
        titleRect.offsetMin = Vector2.zero;
        titleRect.offsetMax = Vector2.zero;

        var title = titleObject.GetComponent<Text>();
        title.text = "MAFIA ONLINE";
        title.alignment = TextAnchor.MiddleCenter;
        title.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
        title.fontSize = 76;
        title.fontStyle = FontStyle.Bold;
        title.color = new Color(0.72f, 0.42f, 1f);
    }
}
