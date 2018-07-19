using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class HotelCodeSuggestionProvider : ISuggestionProvider {

        public HotelCodeSuggestionProvider() {
            this.LoadData("");
        }

        public void LoadData(string wRegion) {
            HotelCodeLst = CRM.Share.Global.OptionLst.HotelLst.GetHotelLst(wRegion);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return HotelCodeLst;
            return HotelCodeLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> HotelCodeLst { get; set; }
    }
}
