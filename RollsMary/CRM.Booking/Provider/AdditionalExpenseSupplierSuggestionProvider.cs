using CRM.Booking.Service;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class AdditionalExpenseSupplierSuggestionProvider : ISuggestionProvider {
        private IBookingRepository __bookingRepository;

        public AdditionalExpenseSupplierSuggestionProvider() {
            SupplierLst = CRM.Share.Global.OptionLst.TravelAgencyList.GetTravelAgencyLst(isIncludeTerminate: false);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;
            return SupplierLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> SupplierLst { get; set; }
    }
}