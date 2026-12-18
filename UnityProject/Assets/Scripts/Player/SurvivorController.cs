using UnityEngine;

namespace SurvivalWorld
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class SurvivorController : MonoBehaviour
    {
        [SerializeField] private float moveSpeed = 5f;
        [SerializeField] private float gravity = -20f;
        [SerializeField] private float jumpHeight = 1.2f;
        [SerializeField] private Transform cameraTransform;
        private CharacterController controller;
        private float verticalVelocity;
        private float yaw;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            yaw = transform.eulerAngles.y;
        }

        private void Update()
        {
            if (cameraTransform == null) return;
            yaw += Input.GetAxis("Mouse X") * 2.2f;
            transform.rotation = Quaternion.Euler(0f, yaw, 0f);
            float x = Input.GetAxisRaw("Horizontal");
            float z = Input.GetAxisRaw("Vertical");
            Vector3 move = (transform.right * x + transform.forward * z).normalized;
            if (controller.isGrounded)
            {
                if (verticalVelocity < 0f) verticalVelocity = -2f;
                if (Input.GetButtonDown("Jump"))
                    verticalVelocity = Mathf.Sqrt(jumpHeight * -2f * gravity);
            }
            verticalVelocity += gravity * Time.deltaTime;
            controller.Move((move * moveSpeed + Vector3.up * verticalVelocity) * Time.deltaTime);
        }

        public void SetCamera(Transform target) => cameraTransform = target;
    }
}
