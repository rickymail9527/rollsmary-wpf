using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace RollsMary.Base.Provider {
    public class AutoCompleteProvider : ISuggestionProvider {
        public AutoCompleteProvider() { }
        public AutoCompleteProvider(List<Option> dataLst) {
            if (dataLst == null) {
                dataLst = new List<Option>();
                dataLst.Add(new Option { Title = string.Empty, Key = "0" });
            }
            DataLst = dataLst;
        }
        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return DataLst;

            return DataLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> DataLst { get; set; }
    }
}
