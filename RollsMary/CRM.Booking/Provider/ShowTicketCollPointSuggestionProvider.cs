using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class ShowTicketCollPointSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> ShowTicketCollPoint { get; }

        public ShowTicketCollPointSuggestionProvider(IEnumerable<Option> ticketCollectionPointLst) {
            this.ShowTicketCollPoint = ticketCollectionPointLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            return string.IsNullOrWhiteSpace(filter) ? ShowTicketCollPoint : ShowTicketCollPoint?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
        }
    }
}