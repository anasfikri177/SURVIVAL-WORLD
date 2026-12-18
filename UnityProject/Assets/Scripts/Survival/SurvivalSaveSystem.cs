using System;
using System.IO;
using UnityEngine;

namespace SurvivalWorld
{
    [DisallowMultipleComponent]
    public sealed class SurvivalSaveSystem : MonoBehaviour
    {
        [SerializeField, Min(5f)] private float autosaveInterval = 45f;
        [SerializeField] private KeyCode saveKey = KeyCode.F5;
        [SerializeField] private KeyCode loadKey = KeyCode.F9;

        private SurvivalStats stats;
        private SurvivalInventory inventory;
        private float autosaveTimer;
        private string SavePath => Path.Combine(Application.persistentDataPath, "survival-world-save.json");

        [Serializable]
        private sealed class SaveData
        {
            public int version = 1;
            public float health;
            public float hunger;
            public float thirst;
            public InventoryEntry[] inventory;
        }

        private void Awake()
        {
            stats = GetComponent<SurvivalStats>();
            inventory = GetComponent<SurvivalInventory>();
        }

        private void Start()
        {
            Load();
        }

        private void Update()
        {
            if (Input.GetKeyDown(saveKey)) Save();
            if (Input.GetKeyDown(loadKey)) Load();

            autosaveTimer += Time.deltaTime;
            if (autosaveTimer >= autosaveInterval)
            {
                autosaveTimer = 0f;
                Save();
            }
        }

        public void Save()
        {
            if (stats == null || inventory == null) return;
            SaveData data = new SaveData
            {
                health = stats.health,
                hunger = stats.hunger,
                thirst = stats.thirst,
                inventory = inventory.CreateSnapshot()
            };

            try
            {
                string temporaryPath = SavePath + ".tmp";
                File.WriteAllText(temporaryPath, JsonUtility.ToJson(data, true));
                if (File.Exists(SavePath)) File.Delete(SavePath);
                File.Move(temporaryPath, SavePath);
                Debug.Log("SURVIVAL WORLD: progress saved.");
            }
            catch (Exception exception)
            {
                Debug.LogError("SURVIVAL WORLD: save failed. " + exception.Message);
            }
        }

        public bool Load()
        {
            if (stats == null || inventory == null || !File.Exists(SavePath)) return false;
            try
            {
                SaveData data = JsonUtility.FromJson<SaveData>(File.ReadAllText(SavePath));
                if (data == null || data.version != 1) return false;
                stats.health = Mathf.Clamp(data.health, 0f, 100f);
                stats.hunger = Mathf.Clamp(data.hunger, 0f, 100f);
                stats.thirst = Mathf.Clamp(data.thirst, 0f, 100f);
                inventory.Restore(data.inventory);
                Debug.Log("SURVIVAL WORLD: progress loaded.");
                return true;
            }
            catch (Exception exception)
            {
                Debug.LogError("SURVIVAL WORLD: load failed. " + exception.Message);
                return false;
            }
        }

        private void OnApplicationPause(bool paused)
        {
            if (paused) Save();
        }

        private void OnApplicationQuit()
        {
            Save();
        }
    }
}
