using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class ShowTicketSupplierSuggestionProvider : ISuggestionProvider {

        public ShowTicketSupplierSuggestionProvider(IEnumerable<Option> supplierLst) {
            this.SupplierLst = supplierLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;

            return SupplierLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> SupplierLst { get; set; }
    }
}