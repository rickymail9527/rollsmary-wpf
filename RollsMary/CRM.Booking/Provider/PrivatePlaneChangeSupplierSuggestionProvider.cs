using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class PrivatePlaneChangeSupplierSuggestionProvider : ISuggestionProvider {

        public PrivatePlaneChangeSupplierSuggestionProvider(IEnumerable<Option> supplier) {
            this.Supplier = supplier;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return Supplier;

            if (Supplier != null) {
                return Supplier
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
            } else {
                return Supplier = new List<Option>();
            }

        }

        public IEnumerable<Option> Supplier { get; set; }
    }
}