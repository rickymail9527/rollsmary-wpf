using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Marketing.Provider {
    public class ContactTranApproverSuggestionProvider : ISuggestionProvider {
        public ContactTranApproverSuggestionProvider(IEnumerable<Option> list) {
            this.ApproverLst = list;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ApproverLst;

            if (ApproverLst != null) {
                return ApproverLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
            } else {
                return ApproverLst = new List<Option>();
            }

        }

        public IEnumerable<Option> ApproverLst { get; set; }
    }
}
