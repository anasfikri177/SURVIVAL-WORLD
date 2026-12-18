using System.Collections.Generic;
using UnityEngine;

namespace SurvivalWorld
{
    public sealed class SurvivalHUD : MonoBehaviour
    {
        [SerializeField] private SurvivalStats stats;
        [SerializeField] private SurvivalInventory inventory;
        [SerializeField] private PlayerInteractor interactor;
        private GUIStyle bodyStyle;
        private GUIStyle barStyle;
        private GUIStyle fillStyle;
        private GUIStyle promptStyle;

        private void Awake()
        {
            if (stats == null) stats = GetComponent<SurvivalStats>();
            if (inventory == null) inventory = GetComponent<SurvivalInventory>();
            if (interactor == null) interactor = GetComponent<PlayerInteractor>();
        }

        private void OnGUI()
        {
            EnsureStyles();
            DrawBar(new Rect(18, 18, 220, 20), "HEALTH", stats != null ? stats.health : 0f);
            DrawBar(new Rect(18, 44, 220, 20), "HUNGER", stats != null ? stats.hunger : 0f);
            DrawBar(new Rect(18, 70, 220, 20), "THIRST", stats != null ? stats.thirst : 0f);

            GUI.Label(new Rect(18, 102, 420, 24), "WASD Move | Shift Sprint | Space Jump", bodyStyle);
            GUI.Label(new Rect(18, 124, 520, 24), "Hold RMB + Mouse Look | Esc Unlock Cursor | E Collect", bodyStyle);
            GUI.Label(new Rect(18, 146, 520, 24), "C Craft Campfire (5 Wood + 3 Stone) | B Craft Bandage (3 Berries)", bodyStyle);

            if (inventory != null)
            {
                string contents = "BACKPACK  ";
                foreach (KeyValuePair<string, int> item in inventory.Items)
                    contents += item.Key + ": " + item.Value + "   ";
                GUI.Label(new Rect(18, 176, Mathf.Max(250, Screen.width - 36), 28), contents, bodyStyle);
            }

            if (interactor != null && !string.IsNullOrEmpty(interactor.CurrentPrompt))
                GUI.Label(new Rect(Screen.width * 0.5f - 160f, Screen.height - 92f, 320f, 34f),
                    interactor.CurrentPrompt, promptStyle);
        }

        private void DrawBar(Rect rect, string label, float value)
        {
            GUI.Box(rect, GUIContent.none, barStyle);
            Rect fill = rect;
            fill.width *= Mathf.Clamp01(value / 100f);
            GUI.Box(fill, GUIContent.none, fillStyle);
            GUI.Label(new Rect(rect.x + 7, rect.y, rect.width - 10, rect.height),
                label + "  " + Mathf.RoundToInt(value), bodyStyle);
        }

        private void EnsureStyles()
        {
            if (bodyStyle != null) return;
            bodyStyle = new GUIStyle(GUI.skin.label)
            {
                fontSize = 13,
                normal = { textColor = Color.white }
            };
            barStyle = new GUIStyle(GUI.skin.box);
            fillStyle = new GUIStyle(GUI.skin.box);
            promptStyle = new GUIStyle(GUI.skin.label)
            {
                alignment = TextAnchor.MiddleCenter,
                fontSize = 18,
                fontStyle = FontStyle.Bold,
                normal = { textColor = Color.white }
            };
        }
    }
}
