using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Marketing.Provider {
    public class GiftDepartureSuggestionProvider : ISuggestionProvider {
        public GiftDepartureSuggestionProvider() {
            DepartmentLst = RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept;

        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return DepartmentLst;

            return DepartmentLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> DepartmentLst { get; set; }
    }
}
