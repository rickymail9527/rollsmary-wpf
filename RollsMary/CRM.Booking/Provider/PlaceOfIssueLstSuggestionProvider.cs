using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class PlaceOfIssueLstSuggestionProvider : ISuggestionProvider {

        public PlaceOfIssueLstSuggestionProvider() {
            PlaceOfIssueLst = Helper.Utils.GetLookupList("ID_ISSUE_PLACE");
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return PlaceOfIssueLst;

            return PlaceOfIssueLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> PlaceOfIssueLst { get; set; }
    }
}