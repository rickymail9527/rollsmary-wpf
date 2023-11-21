using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class EvenCodeRegionSuggestionProvider : ISuggestionProvider {

        public EvenCodeRegionSuggestionProvider() {
            RegionLst = Helper.Utils.GetLookupList("REGION").ToList();
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RegionLst;
            return RegionLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> RegionLst { get; set; }
    }
}
