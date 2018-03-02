using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class HotelSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> HotelLst { get; }

        public HotelSuggestionProvider(IEnumerable<Option> _hotelLst) {
            HotelLst = _hotelLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            paramIn = string.IsNullOrWhiteSpace(paramIn) ? string.Empty : paramIn.ToUpper().Trim();

            if (string.IsNullOrWhiteSpace(filter)) return HotelLst?.Where(rg => rg.Key == paramIn);

            return HotelLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .Where(rg => rg.Key == paramIn)
                    .ToList();
        }
    }
}