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

        public void Clear()
        {
            items.Clear();
        }

        public void Restore(IEnumerable<InventoryEntry> entries)
        {
            items.Clear();
            if (entries == null) return;
            foreach (InventoryEntry entry in entries)
            {
                if (entry != null && !string.IsNullOrWhiteSpace(entry.item) && entry.count > 0)
                    Add(entry.item, entry.count);
            }
        }

        public InventoryEntry[] CreateSnapshot()
        {
            InventoryEntry[] snapshot = new InventoryEntry[items.Count];
            int index = 0;
            foreach (KeyValuePair<string, int> item in items)
                snapshot[index++] = new InventoryEntry { item = item.Key, count = item.Value };
            return snapshot;
        }
    }

    [System.Serializable]
    public sealed class InventoryEntry
    {
        public string item;
        public int count;
    }
}
