using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class HeliLocationSuggestionProvider : ISuggestionProvider {

        public HeliLocationSuggestionProvider() {
            LocationLst = Helper.Utils.GetLookupList("HELICOPTER_BOOKING_LOCATION");
        }

        public HeliLocationSuggestionProvider(IEnumerable<Option> _supplierLst) {
            this.LocationLst = _supplierLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return LocationLst;

            return LocationLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> LocationLst { get; set; }
    }
}