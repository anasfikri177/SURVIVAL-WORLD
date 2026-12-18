using UnityEngine;

namespace SurvivalWorld
{
    public sealed class ResourceNode : MonoBehaviour
    {
        public enum ResourceType { Wood, Stone, Berries }

        [SerializeField] private ResourceType resourceType;
        [SerializeField, Min(1)] private int amount = 1;
        [SerializeField, Min(0.5f)] private float interactionRange = 3f;
        private bool collected;

        public ResourceType Type => resourceType;
        public int Amount => amount;
        public float InteractionRange => interactionRange;
        public string DisplayName => resourceType.ToString();

        public bool TryCollect(SurvivalInventory inventory)
        {
            if (collected || inventory == null) return false;

            if (resourceType == ResourceType.Berries)
            {
                SurvivalStats stats = inventory.GetComponent<SurvivalStats>();
                if (stats != null) stats.RestoreFood(18f);
            }

            inventory.Add(resourceType.ToString(), amount);
            collected = true;
            Destroy(gameObject);
            return true;
        }
    }
}
