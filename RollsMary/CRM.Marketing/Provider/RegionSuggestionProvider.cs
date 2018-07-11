using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Marketing.Provider {
    public class RegionSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> RegionList { get; set; }

        public RegionSuggestionProvider(IEnumerable<Option> regionLst) {
            this.RegionList = regionLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RegionList;
            return RegionList?
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }
    }

}
