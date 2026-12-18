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
            if (!items.ContainsKey(item)) items[item] = 0;
            items[item] += Mathf.Max(0, count);
        }

        public int Count(string item) => items.TryGetValue(item, out int value) ? value : 0;
    }
}
