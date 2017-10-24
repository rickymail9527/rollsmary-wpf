using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class RoomBookingChangeSuggestionProvider : ISuggestionProvider {

        public RoomBookingChangeSuggestionProvider(IEnumerable<Option> resultlst) {
            this.Resultlst = resultlst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return Resultlst;

            return Resultlst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> Resultlst { get; set; }
    }
}