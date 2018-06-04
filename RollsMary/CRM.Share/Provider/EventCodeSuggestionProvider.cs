using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class EventCodeSuggestionProvider : ISuggestionProvider {
        public void LoadData() {
            EventCodeLst = CRM.Share.Global.OptionLst.EventCodeLst.GetEvenCodeLst(isIncludeTerminate: false);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return EventCodeLst;
            return EventCodeLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> EventCodeLst { get; set; }
    }
}