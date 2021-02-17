using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Other.Provider {
    public class DepartmentSuggestionProvider : ISuggestionProvider {
        public DepartmentSuggestionProvider() {
            ReceivedDeptCdLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ReceivedDeptCdLst;

            return ReceivedDeptCdLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> ReceivedDeptCdLst { get; set; }
    }
}
