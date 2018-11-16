using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class CitySuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> CityList { get; set; }

        public CitySuggestionProvider(IEnumerable<Option> cityLst) {
            this.CityList = cityLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return CityList;

            return CityList?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}