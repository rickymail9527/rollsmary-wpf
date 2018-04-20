using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class WarehouseSuggestionProvider : ISuggestionProvider {
        public WarehouseSuggestionProvider() {
         
        }
        public WarehouseSuggestionProvider(IEnumerable<Option> warehouseLst) {
            this.WarehouseLst = warehouseLst;
        }
        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return WarehouseLst;

            if (WarehouseLst != null) {
                return WarehouseLst
                   .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                   .ToList();
            } else {
                return WarehouseLst = new List<Option>();
            }
        }

        public IEnumerable<Option> WarehouseLst { get; set; }
    }
}
