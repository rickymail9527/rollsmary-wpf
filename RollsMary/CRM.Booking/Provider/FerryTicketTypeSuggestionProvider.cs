using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class FerryTicketTypeSuggestionProvider : ISuggestionProvider {

        public FerryTicketTypeSuggestionProvider() {
            RouteTicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
            if (RouteTicketTypeLst != null && RouteTicketTypeLst.ToList().Count > 0) {
                RouteTicketTypeLst = new ObservableCollection<Option>(RouteTicketTypeLst.Where(obj => obj.Key != "CO" && obj.Key != "CT"));
            }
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