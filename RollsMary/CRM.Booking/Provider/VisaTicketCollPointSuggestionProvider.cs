using CRM.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class VisaTicketCollPointSuggestionProvider : ISuggestionProvider {

        private static IEnumerable<Option> __ticketCollectionPointLst;
        public async void LoadData() {
            __ticketCollectionPointLst = await Task.Factory.StartNew(() => TicketCollectionPointLst.GetVisaTicketCollectionPointLst(isIncludeTerminate: false));
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            return string.IsNullOrWhiteSpace(filter) ? __ticketCollectionPointLst : __ticketCollectionPointLst?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0);
        }
    }
}