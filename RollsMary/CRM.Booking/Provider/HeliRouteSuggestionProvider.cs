using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class HeliRouteSuggestionProvider : ISuggestionProvider {

        public HeliRouteSuggestionProvider() {
            RouteLst = CRM.Share.Global.OptionLst.RouteLst.GetHeliRouteLst(isIncludeTerminate: false);
        }

        public HeliRouteSuggestionProvider(IEnumerable<Option> _routeList) {
            this.RouteLst = _routeList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RouteLst;

            return RouteLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> RouteLst { get; set; }
    }
}