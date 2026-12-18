using UnityEngine;

namespace SurvivalWorld
{
    public sealed class CraftingSystem : MonoBehaviour
    {
        [SerializeField] private SurvivalInventory inventory;

        private void Awake()
        {
            if (inventory == null) inventory = GetComponent<SurvivalInventory>();
        }

        private void Update()
        {
            if (Input.GetKeyDown(KeyCode.C))
                Debug.Log(TryCraftCampfire() ? "Crafted: Campfire Kit" : "Campfire needs 5 Wood and 3 Stone.");
            if (Input.GetKeyDown(KeyCode.B))
                Debug.Log(TryCraftBandage() ? "Crafted: Bandage" : "Bandage needs 3 Berries.");
        }

        public bool TryCraftCampfire()
        {
            if (inventory == null || inventory.Count("Wood") < 5 || inventory.Count("Stone") < 3)
                return false;
            inventory.Remove("Wood", 5);
            inventory.Remove("Stone", 3);
            inventory.Add("Campfire Kit", 1);
            return true;
        }

        public bool TryCraftBandage()
        {
            if (inventory == null || inventory.Count("Berries") < 3)
                return false;
            inventory.Remove("Berries", 3);
            inventory.Add("Bandage", 1);
            return true;
        }
    }
}
