using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class StaffSuggestionProvider : ISuggestionProvider {

        public StaffSuggestionProvider(IEnumerable<Option> stafflist) {
            this.StaffList = stafflist;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return StaffList;

            if (StaffList != null) {
                return StaffList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
            } else {
                return StaffList = new List<Option>();
            }

        }

        public IEnumerable<Option> StaffList { get; set; }
    }
}