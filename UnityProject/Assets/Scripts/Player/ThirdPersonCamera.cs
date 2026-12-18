using UnityEngine;

namespace SurvivalWorld
{
    public sealed class ThirdPersonCamera : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField] private Vector3 pivotOffset = new Vector3(0f, 1.45f, 0f);
        [SerializeField] private float distance = 4.5f;
        [SerializeField] private float sensitivity = 2.2f;
        [SerializeField] private float pitchMin = -25f;
        [SerializeField] private float pitchMax = 65f;
        [SerializeField] private float collisionRadius = 0.2f;
        [SerializeField] private LayerMask collisionMask = ~0;

        private float yaw;
        private float pitch = 12f;

        public void SetTarget(Transform value)
        {
            target = value;
            if (target != null) yaw = target.eulerAngles.y;
        }

        private void LateUpdate()
        {
            if (target == null) return;

            if (Input.GetMouseButtonDown(1)) Cursor.lockState = CursorLockMode.Locked;
            if (Input.GetKeyDown(KeyCode.Escape)) Cursor.lockState = CursorLockMode.None;

            if (Cursor.lockState == CursorLockMode.Locked || Input.GetMouseButton(1))
            {
                yaw += Input.GetAxis("Mouse X") * sensitivity;
                pitch -= Input.GetAxis("Mouse Y") * sensitivity;
            }

            pitch = Mathf.Clamp(pitch, pitchMin, pitchMax);
            Quaternion rotation = Quaternion.Euler(pitch, yaw, 0f);
            Vector3 pivot = target.position + pivotOffset;
            Vector3 desired = pivot + rotation * (Vector3.back * distance);
            Vector3 direction = desired - pivot;
            float allowedDistance = distance;

            if (Physics.SphereCast(pivot, collisionRadius, direction.normalized, out RaycastHit hit,
                distance, collisionMask, QueryTriggerInteraction.Ignore))
            {
                if (hit.transform != target && !hit.transform.IsChildOf(target))
                    allowedDistance = Mathf.Max(0.35f, hit.distance - 0.08f);
            }

            transform.position = pivot + direction.normalized * allowedDistance;
            transform.rotation = rotation;
        }
    }
}
