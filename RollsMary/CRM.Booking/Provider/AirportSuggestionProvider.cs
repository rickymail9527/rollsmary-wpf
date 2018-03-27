using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class AirportSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> AirportLst;

        public AirportSuggestionProvider() {
            this.LoadData();
        }

        public async void LoadData() {
            AirportLst = await Task.Factory.StartNew(() => CRM.Share.Global.OptionLst.AirportLst.GetAirportLst(isIncludeTerminate: false));
        }

        public AirportSuggestionProvider(IEnumerable<Option> airportLst) {
            this.AirportLst = airportLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return AirportLst;

            return AirportLst?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}