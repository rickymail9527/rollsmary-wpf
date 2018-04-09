using CRM.Booking.BookingService;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class RestaurantOptionProvider : ISuggestionProvider {
        public RestaurantOptionProvider(IEnumerable<GetRestaurantSettings_BookingResult> _restaurantLst) {
            if (_restaurantLst?.Count() > 0) {
                RestaurantTypeLst = _restaurantLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Key);
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RestaurantTypeLst;
            return RestaurantTypeLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> RestaurantTypeLst { get; set; }
    }
}