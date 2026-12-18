using UnityEngine;

namespace SurvivalWorld
{
    public sealed class SurvivalStats : MonoBehaviour
    {
        [Range(0, 100)] public float health = 100f;
        [Range(0, 100)] public float hunger = 100f;
        [Range(0, 100)] public float thirst = 100f;
        [SerializeField] private float hungerLossPerMinute = 1.2f;
        [SerializeField] private float thirstLossPerMinute = 2f;

        private void Update()
        {
            hunger = Mathf.Max(0f, hunger - hungerLossPerMinute / 60f * Time.deltaTime);
            thirst = Mathf.Max(0f, thirst - thirstLossPerMinute / 60f * Time.deltaTime);
            if (hunger <= 0f || thirst <= 0f)
                health = Mathf.Max(0f, health - 2f / 60f * Time.deltaTime);
        }

        public void RestoreFood(float amount) => hunger = Mathf.Clamp(hunger + amount, 0f, 100f);
        public void RestoreWater(float amount) => thirst = Mathf.Clamp(thirst + amount, 0f, 100f);
        public void Damage(float amount) => health = Mathf.Max(0f, health - amount);
    }
}
