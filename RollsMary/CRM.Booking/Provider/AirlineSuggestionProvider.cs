using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class AirlineSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> _airlineLst;

        public AirlineSuggestionProvider() {
            this.LoadData();
        }

        private async void LoadData() {
            _airlineLst = await Task.Factory.StartNew(() => Helper.Utils.GetLookupList("AIRLINES"));
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return _airlineLst;

            return _airlineLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}