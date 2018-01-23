using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class ItemSuggestionProvider : ISuggestionProvider {
        public ItemSuggestionProvider(IEnumerable<Option> itemLst) {
            this.ItemLst = itemLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ItemLst;

            if (ItemLst != null) {
                return ItemLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
            } else {
                return ItemLst = new List<Option>();
            }

        }

        public IEnumerable<Option> ItemLst { get; set; }
    }
}
