using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class LotNoSuggestionProvider : ReadOnlyObservableCollection<Option>, ISuggestionProvider {
        public LotNoSuggestionProvider(ObservableCollection<Option> list) : base(list) {

        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return this;

            return this.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
        }
    }
}
