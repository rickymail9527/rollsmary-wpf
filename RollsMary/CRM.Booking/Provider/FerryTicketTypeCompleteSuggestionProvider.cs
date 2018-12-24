using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class FerryTicketTypeCompleteSuggestionProvider : ISuggestionProvider {

        public FerryTicketTypeCompleteSuggestionProvider() {
            RouteTicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RouteTicketTypeLst;

            return RouteTicketTypeLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> RouteTicketTypeLst { get; set; }
    }
}