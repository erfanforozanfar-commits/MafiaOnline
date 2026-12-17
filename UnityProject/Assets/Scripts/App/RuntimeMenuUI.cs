using System.Collections.Generic;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace MafiaOnline.App
{
    [RequireComponent(typeof(ScreenRouter))]
    public sealed class RuntimeMenuUI : MonoBehaviour
    {
        private static readonly Color Background = new Color(0.055f, 0.035f, 0.09f);
        private static readonly Color Panel = new Color(0.13f, 0.08f, 0.20f);
        private static readonly Color Accent = new Color(0.55f, 0.28f, 0.88f);
        private ScreenRouter router;
        private TextMeshProUGUI heading;
        private TextMeshProUGUI body;
        private readonly List<Button> navigationButtons = new List<Button>();

        private void Awake()
        {
            router = GetComponent<ScreenRouter>();
            BuildCanvas();
            router.ScreenChanged += Render;
            Render(router.CurrentScreen);
        }

        private void OnDestroy()
        {
            if (router != null) router.ScreenChanged -= Render;
        }

        private void BuildCanvas()
        {
            var canvasObject = new GameObject("MafiaOnlineCanvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            canvasObject.transform.SetParent(transform, false);
            var canvas = canvasObject.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            var scaler = canvasObject.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1080, 1920);
            scaler.matchWidthOrHeight = 0.5f;

            var background = CreatePanel(canvasObject.transform, "Background", Background);
            Stretch(background.rectTransform);

            heading = CreateText(background.transform, "Title", 54, TextAlignmentOptions.Center);
            heading.rectTransform.anchorMin = new Vector2(0.05f, 0.82f);
            heading.rectTransform.anchorMax = new Vector2(0.95f, 0.96f);
            heading.text = "مافیا آنلاین";

            body = CreateText(background.transform, "Content", 34, TextAlignmentOptions.Center);
            body.rectTransform.anchorMin = new Vector2(0.08f, 0.30f);
            body.rectTransform.anchorMax = new Vector2(0.92f, 0.78f);

            var menu = CreatePanel(background.transform, "Navigation", Panel);
            menu.rectTransform.anchorMin = new Vector2(0.03f, 0.03f);
            menu.rectTransform.anchorMax = new Vector2(0.97f, 0.25f);
            var layout = menu.gameObject.AddComponent<HorizontalLayoutGroup>();
            layout.padding = new RectOffset(12, 12, 18, 18);
            layout.spacing = 8;
            layout.childControlWidth = true;
            layout.childControlHeight = true;
            layout.childForceExpandWidth = true;
            layout.childForceExpandHeight = true;

            AddNavigation(menu.transform, "خانه", AppScreen.Home);
            AddNavigation(menu.transform, "پروفایل", AppScreen.Profile);
            AddNavigation(menu.transform, "فروشگاه", AppScreen.Store);
            AddNavigation(menu.transform, "اتاق‌ها", AppScreen.GameRooms);
            AddNavigation(menu.transform, "رتبه‌بندی", AppScreen.Rankings);
        }

        private void Render(AppScreen screen)
        {
            heading.text = "مافیا آنلاین";
            switch (screen)
            {
                case AppScreen.Home:
                    body.text = "به مافیا آنلاین خوش آمدید\n\nاتاق بازی بسازید یا به یک بازی بپیوندید.";
                    break;
                case AppScreen.Profile:
                    body.text = "پروفایل کاربر\n\nویرایش اطلاعات و تصویر پروفایل";
                    break;
                case AppScreen.Store:
                    body.text = "فروشگاه\n\nآواتارها، برچسب‌ها و آیتم‌های نمایشی";
                    break;
                case AppScreen.GameRooms:
                    body.text = "اتاق‌های بازی\n\nاتصال به سرور برای نمایش اتاق‌های واقعی لازم است.";
                    break;
                case AppScreen.Rankings:
                    body.text = "رتبه‌بندی بازیکنان\n\nاطلاعات رتبه‌بندی پس از اتصال سرور نمایش داده می‌شود.";
                    break;
                case AppScreen.Friends:
                    body.text = "دوستان";
                    break;
                case AppScreen.Messages:
                    body.text = "پیام‌ها";
                    break;
                case AppScreen.Settings:
                    body.text = "تنظیمات";
                    break;
                default:
                    body.text = screen.ToString();
                    break;
            }
        }

        private void AddNavigation(Transform parent, string label, AppScreen screen)
        {
            var go = new GameObject("Nav_" + screen, typeof(Image), typeof(Button), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            go.GetComponent<Image>().color = Accent;
            var button = go.GetComponent<Button>();
            button.onClick.AddListener(() => router.NavigateTo(screen));
            var text = CreateText(go.transform, "Label", 25, TextAlignmentOptions.Center);
            Stretch(text.rectTransform);
            text.text = label;
            navigationButtons.Add(button);
        }

        private static Image CreatePanel(Transform parent, string name, Color color)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            go.GetComponent<Image>().color = color;
            return go.GetComponent<Image>();
        }

        private static TextMeshProUGUI CreateText(Transform parent, string name, float size, TextAlignmentOptions alignment)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(TextMeshProUGUI));
            go.transform.SetParent(parent, false);
            var text = go.GetComponent<TextMeshProUGUI>();
            text.fontSize = size;
            text.color = Color.white;
            text.alignment = alignment;
            text.enableWordWrapping = true;
            return text;
        }

        private static void Stretch(RectTransform rect)
        {
            rect.anchorMin = Vector2.zero;
            rect.anchorMax = Vector2.one;
            rect.offsetMin = Vector2.zero;
            rect.offsetMax = Vector2.zero;
        }
    }
}