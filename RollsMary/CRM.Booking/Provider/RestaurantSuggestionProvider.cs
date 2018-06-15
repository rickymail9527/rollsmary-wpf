using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class RestaurantSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> RestaurantLst;

        public RestaurantSuggestionProvider(IEnumerable<Option> restaurantLst) {
            this.RestaurantLst = restaurantLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RestaurantLst;

            return RestaurantLst
                    ?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}