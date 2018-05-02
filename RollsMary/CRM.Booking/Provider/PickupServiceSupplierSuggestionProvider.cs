using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class PickupServiceSupplierSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> __supplierLst { get; set; }
        public void LoadData() {
            __supplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetPickupTravelAgencyLst(isIncludeTerminate: false);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __supplierLst;

            return __supplierLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }


    }
}