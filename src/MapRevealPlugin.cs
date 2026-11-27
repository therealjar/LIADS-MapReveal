using BepInEx;
using HarmonyLib;
using UnityEngine;

namespace LIADS.MapReveal
{
    // Practice tool for Lovers in a Dangerous Spacetime.
    // Clears all fog-of-war clouds and reveals friend locations on the map. ON by default; press F9 to turn it off/on.
    [BepInPlugin("liads.practice.mapreveal", "LIADS Map Reveal", "1.0.1")]
    public class MapRevealPlugin : BaseUnityPlugin
    {
        static bool on = true;
        static bool usedThisSession;
        float nextScan;

        void Awake()
        {
            new Harmony("liads.practice.mapreveal").PatchAll(typeof(MapRevealPlugin));
            Logger.LogInfo("Map Reveal loaded: ON (F9 to toggle)");
        }

        void Update()
        {
            if (Input.GetKeyDown(KeyCode.F9))
            {
                on = !on;
                Logger.LogMessage("Map Reveal " + (on ? "ON" : "OFF"));
            }

            if (!on || Time.realtimeSinceStartup < nextScan) return;
            nextScan = Time.realtimeSinceStartup + 0.5f;

            // Same call the game makes when the ship flies through a cloud.
            foreach (CloudRegionComponentController cloud in FindObjectsOfType(typeof(CloudRegionComponentController)))
            {
                cloud.FadeOut();
                usedThisSession = true;
            }

            // Friend (MacGuffin) map icons stay hidden until their MapDiscovery is discovered.
            foreach (MapIconMacGuffinController friendIcon in FindObjectsOfType(typeof(MapIconMacGuffinController)))
            {
                MapDiscovery discovery = friendIcon.GetComponent<MapDiscovery>();
                if (discovery != null) discovery.Discover();
            }
        }

        // Don't let practice runs unlock the "Remove all fog from a level" Steam achievement.
        [HarmonyPatch(typeof(AchievementManager), "unlockAchievement"), HarmonyPrefix]
        static bool BlockFogAchievement(string achievementID)
        {
            return !(usedThisSession && achievementID == AchievementID.RemoveAllFogFromLevel);
        }
    }
}
