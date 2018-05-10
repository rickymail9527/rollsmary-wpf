using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {
    public class AirTicketSupplierSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> __supplierLst;

        public AirTicketSupplierSuggestionProvider(IEnumerable<Option> _supplierLst) {
            this.__supplierLst = _supplierLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __supplierLst;

            return __supplierLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}