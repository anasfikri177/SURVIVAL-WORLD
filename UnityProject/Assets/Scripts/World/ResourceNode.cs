using UnityEngine;

namespace SurvivalWorld
{
    public sealed class ResourceNode : MonoBehaviour
    {
        public enum ResourceType { Wood, Stone, Berries }
        [SerializeField] private ResourceType resourceType;
        [SerializeField] private int amount = 1;
        [SerializeField] private float interactionRange = 3f;
        private bool collected;

        private void Update()
        {
            if (collected || !Input.GetKeyDown(KeyCode.E)) return;
            Camera cam = Camera.main;
            if (cam == null) return;
            if (Physics.Raycast(cam.transform.position, cam.transform.forward, out RaycastHit hit, interactionRange)
                && hit.transform == transform)
            {
                SurvivalInventory inventory = FindFirstObjectByType<SurvivalInventory>();
                if (inventory != null) inventory.Add(resourceType.ToString(), amount);
                collected = true;
                Destroy(gameObject);
            }
        }
    }
}
