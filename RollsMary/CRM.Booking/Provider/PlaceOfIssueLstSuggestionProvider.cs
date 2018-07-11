using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class PlaceOfIssueLstSuggestionProvider : ISuggestionProvider {
        public static IEnumerable<Option> _placeOfIssueLst;
        public void LoadData() {
            _placeOfIssueLst = Helper.Utils.GetLookupList("ID_ISSUE_PLACE");
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return _placeOfIssueLst;

            return _placeOfIssueLst
                    ?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0);
        }


    }
}