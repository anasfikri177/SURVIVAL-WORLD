using System.Collections.Generic;
using UnityEngine;

namespace SurvivalWorld
{
    public sealed class SurvivalHUD : MonoBehaviour
    {
        [SerializeField] private SurvivalStats stats;
        [SerializeField] private SurvivalInventory inventory;
        private GUIStyle titleStyle;
        private GUIStyle bodyStyle;
        private GUIStyle barStyle;
        private GUIStyle fillStyle;

        private void Awake()
        {
            if (stats == null) stats = GetComponent<SurvivalStats>();
            if (inventory == null) inventory = GetComponent<SurvivalInventory>();
        }

        private void OnGUI()
        {
            EnsureStyles();
            DrawBar(new Rect(18, 18, 220, 20), "HEALTH", stats != null ? stats.health : 0f);
            DrawBar(new Rect(18, 44, 220, 20), "HUNGER", stats != null ? stats.hunger : 0f);
            DrawBar(new Rect(18, 70, 220, 20), "THIRST", stats != null ? stats.thirst : 0f);

            GUI.Label(new Rect(18, 102, 360, 28), "WASD Move  |  Shift Sprint  |  Space Jump  |  E Collect", bodyStyle);
            GUI.Label(new Rect(18, 126, 360, 28), "Hold RMB + Mouse to look  |  Esc unlock cursor", bodyStyle);

            if (inventory != null)
            {
                string contents = "BACKPACK  ";
                foreach (KeyValuePair<string, int> item in inventory.Items)
                    contents += item.Key + ": " + item.Value + "   ";
                GUI.Label(new Rect(18, 158, Mathf.Min(Screen.width - 36, 600), 30), contents, bodyStyle);
            }
        }

        private void DrawBar(Rect rect, string label, float value)
        {
            GUI.Box(rect, GUIContent.none, barStyle);
            Rect fill = rect;
            fill.width *= Mathf.Clamp01(value / 100f);
            GUI.Box(fill, GUIContent.none, fillStyle);
            GUI.Label(new Rect(rect.x + 7, rect.y, rect.width - 10, rect.height), label + "  " + Mathf.RoundToInt(value), bodyStyle);
        }

        private void EnsureStyles()
        {
            if (bodyStyle != null) return;
            titleStyle = new GUIStyle(GUI.skin.label) { fontSize = 18, fontStyle = FontStyle.Bold };
            bodyStyle = new GUIStyle(GUI.skin.label) { fontSize = 13, normal = { textColor = Color.white } };
            barStyle = new GUIStyle(GUI.skin.box);
            fillStyle = new GUIStyle(GUI.skin.box);
        }
    }
}
