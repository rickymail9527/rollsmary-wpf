using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class CitySuggestionProvider : ISuggestionProvider {
        public CitySuggestionProvider() {
            CityLst = Helper.Utils.GetLookupList("CITY");

        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return CityLst;

            return CityLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> CityLst { get; set; }
    }
}
