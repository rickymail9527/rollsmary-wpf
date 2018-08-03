using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class TravelPackageTypeSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> __travelPkgLst;

        public TravelPackageTypeSuggestionProvider(IEnumerable<Option> travelPkgTypeLst) {
            this.__travelPkgLst = travelPkgTypeLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __travelPkgLst;

            return __travelPkgLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}