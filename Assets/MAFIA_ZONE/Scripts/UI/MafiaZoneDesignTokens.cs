using UnityEngine;

namespace MafiaZone.UI
{
    /// <summary>Central visual palette and spacing tokens for the MAFIA ZONE interface.</summary>
    [CreateAssetMenu(fileName = "MafiaZoneDesignTokens", menuName = "MAFIA ZONE/UI/Design Tokens")]
    public sealed class MafiaZoneDesignTokens : ScriptableObject
    {
        [Header("Core palette")]
        [SerializeField] private Color background = new Color32(12, 14, 22, 255);
        [SerializeField] private Color surface = new Color32(25, 28, 40, 245);
        [SerializeField] private Color elevatedSurface = new Color32(38, 42, 58, 255);
        [SerializeField] private Color accent = new Color32(126, 48, 196, 255);
        [SerializeField] private Color accentHighlight = new Color32(177, 105, 235, 255);
        [SerializeField] private Color danger = new Color32(190, 48, 64, 255);
        [SerializeField] private Color primaryText = new Color32(246, 244, 250, 255);
        [SerializeField] private Color secondaryText = new Color32(166, 169, 184, 255);
        [SerializeField] private Color divider = new Color32(75, 78, 96, 180);

        [Header("Layout")]
        [SerializeField, Min(0f)] private float cornerRadius = 18f;
        [SerializeField, Min(0f)] private float cardPadding = 18f;
        [SerializeField, Min(0f)] private float sectionSpacing = 14f;

        public Color Background => background;
        public Color Surface => surface;
        public Color ElevatedSurface => elevatedSurface;
        public Color Accent => accent;
        public Color AccentHighlight => accentHighlight;
        public Color Danger => danger;
        public Color PrimaryText => primaryText;
        public Color SecondaryText => secondaryText;
        public Color Divider => divider;
        public float CornerRadius => cornerRadius;
        public float CardPadding => cardPadding;
        public float SectionSpacing => sectionSpacing;
    }
}
