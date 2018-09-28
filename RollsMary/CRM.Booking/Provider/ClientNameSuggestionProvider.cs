using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class ClientNameSuggestionProvider : ISuggestionProvider {
        public ClientNameSuggestionProvider(IEnumerable<Option> clientLst) {
            this.ClientLst = clientLst;
        }
        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ClientLst;

            //return ClientLst
            //        .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
            //        .ToList();

            if (ClientLst != null) {
                return ClientLst
                   .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                   .ToList();
            } else {
                return ClientLst = new List<Option>();
            }
        }

        public IEnumerable<Option> ClientLst { get; set; }
    }
}
