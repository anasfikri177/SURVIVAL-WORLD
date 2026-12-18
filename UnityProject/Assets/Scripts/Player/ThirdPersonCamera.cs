using UnityEngine;

namespace SurvivalWorld
{
    public sealed class ThirdPersonCamera : MonoBehaviour
    {
        [SerializeField] private Transform target;
        [SerializeField] private Vector3 offset = new Vector3(0f, 2.4f, -4.5f);
        [SerializeField] private float sensitivity = 2f;
        [SerializeField] private float pitchMin = -25f;
        [SerializeField] private float pitchMax = 65f;
        private float yaw;
        private float pitch = 12f;

        public void SetTarget(Transform value) => target = value;

        private void LateUpdate()
        {
            if (target == null) return;
            yaw += Input.GetAxis("Mouse X") * sensitivity;
            pitch -= Input.GetAxis("Mouse Y") * sensitivity;
            pitch = Mathf.Clamp(pitch, pitchMin, pitchMax);
            Quaternion rotation = Quaternion.Euler(pitch, yaw, 0f);
            transform.position = target.position + rotation * offset;
            transform.LookAt(target.position + Vector3.up * 1.35f);
        }
    }
}
