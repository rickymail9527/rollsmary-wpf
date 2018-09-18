using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class CheckInTicketCollPointSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> TicketCollectionPointLst { get; }

        public CheckInTicketCollPointSuggestionProvider(IEnumerable<Option> ticketCollectionPointLst) {
            this.TicketCollectionPointLst = ticketCollectionPointLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            return string.IsNullOrWhiteSpace(filter) ? TicketCollectionPointLst : TicketCollectionPointLst?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
        }
    }
}