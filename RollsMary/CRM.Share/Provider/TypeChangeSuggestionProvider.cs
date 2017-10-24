using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class TypeChangeSuggestionProvider : ISuggestionProvider {

        public TypeChangeSuggestionProvider(IEnumerable<Option> typelist) {
            this.TypeList = typelist;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return TypeList;
            return TypeList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> TypeList { get; set; }
    }
}