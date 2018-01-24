using CRM.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class HotelCodeSuggestionProvider : ISuggestionProvider {
        ObservableCollection<Option> _hotelCodeList = new ObservableCollection<Option>();
        public HotelCodeSuggestionProvider() { }

        public void LoadData(string wRegion) {
            _hotelCodeList = Common.GetHotelLst();
            HotelCodeLst = _hotelCodeList?.Where(item => item.wDescr == wRegion);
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
