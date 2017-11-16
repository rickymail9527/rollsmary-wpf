using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class AirlineSuggestionProvider : ISuggestionProvider {

        public AirlineSuggestionProvider() {
            AirlineLst = Helper.Utils.GetLookupList("AIRLINES");
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return AirlineLst;

            return AirlineLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> AirlineLst { get; set; }
    }
}