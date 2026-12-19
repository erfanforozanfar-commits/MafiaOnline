#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.Android;
using UnityEditor.Build;
using UnityEngine;

namespace MafiaZone.EditorTools
{
    public static class MafiaZoneAndroidIconSetup
    {
        private const string IconPath = "Assets/MAFIA_ZONE/Art/AppIcon/MafiaZoneIcon.jpg";

        [MenuItem("MAFIA ZONE/Apply Android App Icon")]
        public static void ApplyAndroidAppIcon()
        {
            var icon = AssetDatabase.LoadAssetAtPath<Texture2D>(IconPath);
            if (icon == null)
            {
                Debug.LogError("MAFIA ZONE icon was not found at: " + IconPath);
                return;
            }

            var target = NamedBuildTarget.Android;

            // Legacy launcher icon slots. Unity requires one texture per reported size.
            var sizes = PlayerSettings.GetIconSizes(target, IconKind.Application);
            if (sizes != null && sizes.Length > 0)
            {
                var legacyIcons = new Texture2D[sizes.Length];
                for (var i = 0; i < legacyIcons.Length; i++)
                    legacyIcons[i] = icon;

                PlayerSettings.SetIcons(target, legacyIcons, IconKind.Application);
            }

            // Fill every layer of Android adaptive and round icon slots.
            // Using the complete supplied artwork keeps the same brand image in each slot.
            ApplyPlatformIconKind(target, AndroidPlatformIconKind.Adaptive, icon);
            ApplyPlatformIconKind(target, AndroidPlatformIconKind.Round, icon);

            AssetDatabase.SaveAssets();
            Debug.Log("MAFIA ZONE Android app icon assigned. Review Android Player Settings before building.");
        }

        private static void ApplyPlatformIconKind(
            NamedBuildTarget target,
            PlatformIconKind kind,
            Texture2D texture)
        {
            var icons = PlayerSettings.GetPlatformIcons(target, kind);
            if (icons == null || icons.Length == 0)
                return;

            foreach (var platformIcon in icons)
            {
                for (var layer = 0; layer < platformIcon.layerCount; layer++)
                    platformIcon.SetTexture(texture, layer);
            }

            PlayerSettings.SetPlatformIcons(target, kind, icons);
        }
    }
}
#endif
