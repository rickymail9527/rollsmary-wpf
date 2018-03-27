using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class LeadingServiceSupplierSuggestionProvider : ISuggestionProvider {

        private static IEnumerable<Option> __supplierLst;

        public void LoadData() {
            __supplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetLeadingTravelAgencyLst(isIncludeTerminate: false);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __supplierLst;

            return __supplierLst
                    ?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}