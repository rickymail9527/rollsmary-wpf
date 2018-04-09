using CRM.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class DepartureSuggestionProvider : ISuggestionProvider {
        private static IEnumerable<Option> __departureCityLst { get; set; }

        public void LoadData() {
            __departureCityLst = Helper.Utils.GetLookupList(CRMConstant.City);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __departureCityLst;

            return __departureCityLst
                    ?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}