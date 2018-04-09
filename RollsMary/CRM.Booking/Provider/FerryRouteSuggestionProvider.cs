using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class FerryRouteSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> RouteLst { get; set; }

        public void LoadData() {
            RouteLst = CRM.Share.Global.OptionLst.RouteLst.GetFerryRouteLst(isIncludeTerminate: false);
        }

        public FerryRouteSuggestionProvider() {

        }

        public FerryRouteSuggestionProvider(IEnumerable<Option> routeLst) {
            RouteLst = routeLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RouteLst;

            return RouteLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }


    }
}