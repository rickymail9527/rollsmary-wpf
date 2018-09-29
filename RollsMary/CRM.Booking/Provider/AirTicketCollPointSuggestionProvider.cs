using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class AirTicketCollPointSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> __ticketCollectionPointLst;

        public AirTicketCollPointSuggestionProvider(IEnumerable<Option> _ticketCollectionPointLst) {
            this.__ticketCollectionPointLst = _ticketCollectionPointLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            return string.IsNullOrWhiteSpace(filter) ? __ticketCollectionPointLst : __ticketCollectionPointLst?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
        }
    }
}