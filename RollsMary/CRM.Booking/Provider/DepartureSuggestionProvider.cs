using CRM.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class DepartureSuggestionProvider : ISuggestionProvider {

        public DepartureSuggestionProvider() {
            DepartureCityLst = Helper.Utils.GetLookupList(CRMConstant.City);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return DepartureCityLst;

            return DepartureCityLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> DepartureCityLst { get; set; }
    }
}