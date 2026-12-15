using UnityEngine;
using UnityEngine.UI;
using UnityEngine.Events;

public class MafiaOnlineBootstrap : MonoBehaviour
{
    private readonly Color backgroundColor = new Color(0.035f, 0.025f, 0.065f, 1f);
    private readonly Color panelColor = new Color(0.085f, 0.065f, 0.13f, 1f);
    private readonly Color purple = new Color(0.56f, 0.28f, 0.92f, 1f);
    private readonly Color brightPurple = new Color(0.72f, 0.48f, 1f, 1f);
    private readonly Color muted = new Color(0.68f, 0.65f, 0.75f, 1f);
    private Text noticeText;
    private GameObject noticePanel;

    private void Start()
    {
        BuildHomeScreen();
    }

    private void BuildHomeScreen()
    {
        var canvasObject = new GameObject("MafiaOnlineCanvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
        var canvas = canvasObject.GetComponent<Canvas>();
        canvas.renderMode = RenderMode.ScreenSpaceOverlay;
        canvas.sortingOrder = 0;

        var scaler = canvasObject.GetComponent<CanvasScaler>();
        scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
        scaler.referenceResolution = new Vector2(1080, 1920);
        scaler.matchWidthOrHeight = 0.5f;

        CreatePanel("Background", canvasObject.transform, backgroundColor, Vector2.zero, Vector2.one);

        // Header: profile and in-game currency
        CreateText("ProfileName", canvasObject.transform, "بازیکن مهمان", 34, TextAnchor.MiddleRight,
            Color.white, new Vector2(0.48f, 0.91f), new Vector2(0.88f, 0.965f));
        CreateText("ProfileUid", canvasObject.transform, "UID: در انتظار ثبت‌نام", 21, TextAnchor.MiddleRight,
            muted, new Vector2(0.48f, 0.885f), new Vector2(0.88f, 0.915f));
        CreateButton("ProfileButton", canvasObject.transform, "پروفایل", new Vector2(0.08f, 0.895f),
            new Vector2(0.34f, 0.96f), panelColor, brightPurple, () => ShowNotice("بخش پروفایل در مرحله بعد تکمیل می‌شود."));
        CreateButton("WalletButton", canvasObject.transform, "سکه  ۰", new Vector2(0.66f, 0.84f),
            new Vector2(0.92f, 0.885f), panelColor, Color.white, () => ShowNotice("فروشگاه و کیف پول به‌زودی اضافه می‌شوند."));

        // Brand
        CreateText("BrandTitle", canvasObject.transform, "مافیا آنلاین", 76, TextAnchor.MiddleCenter,
            brightPurple, new Vector2(0.08f, 0.745f), new Vector2(0.92f, 0.83f));
        CreateText("BrandSubtitle", canvasObject.transform, "شب بازی، هیجان و استراتژی", 28, TextAnchor.MiddleCenter,
            muted, new Vector2(0.08f, 0.71f), new Vector2(0.92f, 0.75f));

        // Featured game card
        CreatePanel("FeaturedCard", canvasObject.transform, panelColor, new Vector2(0.07f, 0.49f), new Vector2(0.93f, 0.685f));
        CreateText("FeaturedEyebrow", canvasObject.transform, "آماده‌ای وارد بازی شوی؟", 34, TextAnchor.MiddleRight,
            Color.white, new Vector2(0.12f, 0.625f), new Vector2(0.88f, 0.675f));
        CreateText("FeaturedDescription", canvasObject.transform, "اتاق بساز یا به جمع بازیکنان بپیوند", 25, TextAnchor.MiddleRight,
            muted, new Vector2(0.12f, 0.585f), new Vector2(0.88f, 0.625f));
        CreateButton("EnterRoomButton", canvasObject.transform, "ورود به اتاق", new Vector2(0.12f, 0.515f),
            new Vector2(0.52f, 0.57f), purple, Color.white, () => ShowNotice("فهرست اتاق‌ها در مرحله بعد متصل می‌شود."));
        CreateButton("CreateRoomButton", canvasObject.transform, "ساخت اتاق خصوصی", new Vector2(0.55f, 0.515f),
            new Vector2(0.88f, 0.57f), new Color(0.16f, 0.12f, 0.23f, 1f), brightPurple,
            () => ShowNotice("ساخت اتاق خصوصی در مرحله بعد پیاده‌سازی می‌شود."));

        // Shortcuts
        CreateText("ShortcutTitle", canvasObject.transform, "دسترسی سریع", 36, TextAnchor.MiddleRight,
            Color.white, new Vector2(0.1f, 0.425f), new Vector2(0.9f, 0.475f));
        CreateButton("FriendsButton", canvasObject.transform, "دوستان", new Vector2(0.07f, 0.335f),
            new Vector2(0.35f, 0.415f), panelColor, Color.white, () => ShowNotice("فهرست دوستان هنوز فعال نیست."));
        CreateButton("GroupsButton", canvasObject.transform, "گروه‌ها", new Vector2(0.37f, 0.335f),
            new Vector2(0.65f, 0.415f), panelColor, Color.white, () => ShowNotice("بخش گروه‌ها به‌زودی اضافه می‌شود."));
        CreateButton("StoreButton", canvasObject.transform, "فروشگاه", new Vector2(0.67f, 0.335f),
            new Vector2(0.93f, 0.415f), panelColor, Color.white, () => ShowNotice("فروشگاه در مرحله بعد ساخته می‌شود."));

        // Bottom navigation
        CreatePanel("BottomNavigation", canvasObject.transform, new Color(0.065f, 0.05f, 0.105f, 1f),
            new Vector2(0f, 0.025f), new Vector2(1f, 0.105f));
        CreateButton("HomeTab", canvasObject.transform, "خانه", new Vector2(0.04f, 0.035f),
            new Vector2(0.23f, 0.095f), purple, Color.white, () => ShowNotice("شما در صفحه خانه هستید."));
        CreateButton("GamesTab", canvasObject.transform, "بازی‌ها", new Vector2(0.27f, 0.035f),
            new Vector2(0.46f, 0.095f), panelColor, Color.white, () => ShowNotice("بخش بازی‌ها به‌زودی فعال می‌شود."));
        CreateButton("RankingTab", canvasObject.transform, "رتبه‌بندی", new Vector2(0.50f, 0.035f),
            new Vector2(0.72f, 0.095f), panelColor, Color.white, () => ShowNotice("رتبه‌بندی هنوز به سرور متصل نیست."));
        CreateButton("ProfileTab", canvasObject.transform, "پروفایل", new Vector2(0.76f, 0.035f),
            new Vector2(0.96f, 0.095f), panelColor, Color.white, () => ShowNotice("بخش پروفایل در مرحله بعد تکمیل می‌شود."));

        noticePanel = CreatePanel("NoticePanel", canvasObject.transform, new Color(0.19f, 0.12f, 0.27f, 0.98f),
            new Vector2(0.1f, 0.14f), new Vector2(0.9f, 0.22f));
        noticeText = CreateText("NoticeText", noticePanel.transform, "", 25, TextAnchor.MiddleCenter,
            Color.white, Vector2.zero, Vector2.one);
        noticePanel.SetActive(false);
    }

    private GameObject CreatePanel(string objectName, Transform parent, Color color, Vector2 anchorMin, Vector2 anchorMax)
    {
        var panel = new GameObject(objectName, typeof(RectTransform), typeof(Image));
        panel.transform.SetParent(parent, false);
        var rect = panel.GetComponent<RectTransform>();
        rect.anchorMin = anchorMin;
        rect.anchorMax = anchorMax;
        rect.offsetMin = Vector2.zero;
        rect.offsetMax = Vector2.zero;
        panel.GetComponent<Image>().color = color;
        return panel;
    }

    private Text CreateText(string objectName, Transform parent, string value, int fontSize, TextAnchor alignment,
        Color color, Vector2 anchorMin, Vector2 anchorMax)
    {
        var textObject = new GameObject(objectName, typeof(RectTransform), typeof(Text));
        textObject.transform.SetParent(parent, false);
        var rect = textObject.GetComponent<RectTransform>();
        rect.anchorMin = anchorMin;
        rect.anchorMax = anchorMax;
        rect.offsetMin = new Vector2(8, 4);
        rect.offsetMax = new Vector2(-8, -4);
        var label = textObject.GetComponent<Text>();
        label.text = value;
        label.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
        label.fontSize = fontSize;
        label.alignment = alignment;
        label.color = color;
        label.resizeTextForBestFit = true;
        label.resizeTextMinSize = 16;
        label.resizeTextMaxSize = fontSize;
        label.horizontalOverflow = HorizontalWrapMode.Wrap;
        label.verticalOverflow = VerticalWrapMode.Truncate;
        return label;
    }

    private void CreateButton(string objectName, Transform parent, string caption, Vector2 anchorMin,
        Vector2 anchorMax, Color fill, Color textColor, UnityAction action)
    {
        var buttonObject = CreatePanel(objectName, parent, fill, anchorMin, anchorMax);
        var button = buttonObject.AddComponent<Button>();
        var colors = button.colors;
        colors.normalColor = fill;
        colors.highlightedColor = new Color(Mathf.Min(fill.r + 0.08f, 1f), Mathf.Min(fill.g + 0.08f, 1f),
            Mathf.Min(fill.b + 0.08f, 1f), 1f);
        colors.pressedColor = purple;
        button.colors = colors;
        button.onClick.AddListener(action);
        CreateText(objectName + "Label", buttonObject.transform, caption, 25, TextAnchor.MiddleCenter,
            textColor, Vector2.zero, Vector2.one);
    }

    private void ShowNotice(string message)
    {
        if (noticePanel == null || noticeText == null) return;
        noticeText.text = message;
        noticePanel.SetActive(true);
    }
}
