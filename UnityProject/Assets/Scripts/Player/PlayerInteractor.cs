using UnityEngine;

namespace SurvivalWorld
{
    public sealed class PlayerInteractor : MonoBehaviour
    {
        [SerializeField] private Camera playerCamera;
        [SerializeField] private SurvivalInventory inventory;
        [SerializeField, Min(1f)] private float interactionDistance = 3f;

        public string CurrentPrompt { get; private set; }

        private void Awake()
        {
            if (playerCamera == null) playerCamera = Camera.main;
            if (inventory == null) inventory = GetComponent<SurvivalInventory>();
        }

        private void Update()
        {
            CurrentPrompt = string.Empty;
            if (playerCamera == null || inventory == null) return;

            Ray ray = new Ray(playerCamera.transform.position, playerCamera.transform.forward);
            if (!Physics.Raycast(ray, out RaycastHit hit, interactionDistance, Physics.DefaultRaycastLayers,
                QueryTriggerInteraction.Ignore)) return;

            ResourceNode node = hit.collider.GetComponentInParent<ResourceNode>();
            if (node == null || hit.distance > node.InteractionRange) return;

            CurrentPrompt = "E  Collect " + node.DisplayName + "  +" + node.Amount;
            if (Input.GetKeyDown(KeyCode.E))
                node.TryCollect(inventory);
        }
    }
}
