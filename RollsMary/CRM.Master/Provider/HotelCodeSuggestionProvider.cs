using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    class HotelCodeSuggestionProvider : ISuggestionProvider {
        public HotelCodeSuggestionProvider() {
            ObservableCollection<Option> hotelCodeList = new ObservableCollection<Option>();
            hotelCodeList.Add(new Option { Title = string.Empty, Key = "0" });
            if (SysInfo.Hotel != null && SysInfo.Hotel.Count > 0) {
                foreach (HotelModel result in SysInfo.Hotel.ToList())
                    if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                        hotelCodeList.Add(new Option { Title = result.wEName, Key = result.wCName.ToString() });
                    } else {
                        hotelCodeList.Add(new Option { Title = result.wCName, Key = result.wCName.ToString() });
                    }
            }
            HotelCodeLst = hotelCodeList;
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
