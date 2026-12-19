#if UNITY_EDITOR
using System.Collections.Generic;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace MafiaZone.EditorTools
{
    public sealed class MafiaZoneProjectValidator : IPreprocessBuildWithReport
    {
        private static readonly string[] RequiredPaths =
        {
            "Assets/MAFIA_ZONE/Scripts/Core/MafiaZoneBootstrap.cs",
            "Assets/MAFIA_ZONE/Scripts/Core/MafiaZoneSettings.cs",
            "Assets/MAFIA_ZONE/Scripts/Core/PlayerProfileData.cs",
            "Assets/MAFIA_ZONE/Scripts/Rooms/RoomSeatLayout2D.cs",
            "Assets/MAFIA_ZONE/Scripts/UI/AppNavigationController.cs",
            "Assets/MAFIA_ZONE/Art/AppIcon/MafiaZoneIcon.jpg"
        };

        public int callbackOrder => 0;

        [MenuItem("MAFIA ZONE/Validate Project Foundation")]
        public static void ValidateFromMenu()
        {
            var missing = FindMissingAssets();
            if (missing.Count == 0)
                Debug.Log("MAFIA ZONE foundation check passed: required files are present.");
            else
                Debug.LogError("MAFIA ZONE foundation check found missing assets:\n- " + string.Join("\n- ", missing));
        }

        public void OnPreprocessBuild(BuildReport report)
        {
            var missing = FindMissingAssets();
            if (missing.Count > 0)
                throw new BuildFailedException("MAFIA ZONE is missing required assets: " + string.Join(", ", missing));
        }

        private static List<string> FindMissingAssets()
        {
            var missing = new List<string>();
            foreach (string path in RequiredPaths)
                if (AssetDatabase.LoadMainAssetAtPath(path) == null)
                    missing.Add(path);
            return missing;
        }
    }
}
#endif
