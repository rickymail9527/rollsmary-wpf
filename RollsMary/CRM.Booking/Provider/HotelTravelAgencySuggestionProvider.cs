using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class HotelTravelAgencySuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> HotelLst { get; set; }

        public HotelTravelAgencySuggestionProvider(IEnumerable<Option> supplier) {
            this.HotelLst = supplier;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {

            if (string.IsNullOrWhiteSpace(filter))
                return HotelLst;

            if (HotelLst != null) {
                return HotelLst
                .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                .ToList();
            } else {
                return HotelLst = new List<Option>();
            }

        }
    }
}