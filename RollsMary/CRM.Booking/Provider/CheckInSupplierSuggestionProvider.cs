using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class CheckInSupplierSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> SupplierLst { get; set; }

        public CheckInSupplierSuggestionProvider(IEnumerable<Option> supplierLst) {
            this.SupplierLst = supplierLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;

            return SupplierLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}