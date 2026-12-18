using System.Collections.Generic;
using UnityEngine;

namespace SurvivalWorld
{
    public sealed class SurvivalInventory : MonoBehaviour
    {
        private readonly Dictionary<string, int> items = new Dictionary<string, int>();
        public IReadOnlyDictionary<string, int> Items => items;

        public void Add(string item, int count)
        {
            if (string.IsNullOrWhiteSpace(item) || count <= 0) return;
            if (!items.ContainsKey(item)) items[item] = 0;
            items[item] += count;
        }

        public bool Remove(string item, int count)
        {
            if (count <= 0 || !items.TryGetValue(item, out int current) || current < count)
                return false;

            current -= count;
            if (current == 0) items.Remove(item);
            else items[item] = current;
            return true;
        }

        public int Count(string item) => items.TryGetValue(item, out int value) ? value : 0;
    }
}
