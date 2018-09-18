using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class PersonTraveIssueAtSuggestionProvider : ISuggestionProvider {

        public PersonTraveIssueAtSuggestionProvider() {
            PersonTraveIssueAtLst = (Helper.Utils.GetLookupList("ID_ISSUE_PLACE", false).OrderBy(i => i.Title));
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return PersonTraveIssueAtLst;

            return PersonTraveIssueAtLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> PersonTraveIssueAtLst { get; set; }
    }
}