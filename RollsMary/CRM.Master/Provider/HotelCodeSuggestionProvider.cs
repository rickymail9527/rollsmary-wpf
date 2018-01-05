using CRM.Master.MasterService;
using CRM.Master.Service;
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

            var request = new GetHotelRt {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999
            };
            var repository = new MasterRepository();
            var response = repository.GetHotel(request);

            var hotelList = new List<Option>() { new Option { Title = string.Empty, Key = "" } };
            if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                foreach (var result in response.wLst.ToList()) {
                    if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                        hotelCodeList.Add(new Option { Title = result.wHotelCode + " - " + result.wHotelEname, Key = result.wHotelCode });
                    } else {
                        hotelCodeList.Add(new Option { Title = result.wHotelCode + " - " + result.wDisplayName, Key = result.wHotelCode });
                    }
                }
            }
            /*
            hotelCodeList.Add(new Option { Title = string.Empty, Key = "0" });
            if (SysInfo.Hotel != null && SysInfo.Hotel.Count > 0) {
                foreach (HotelModel result in SysInfo.Hotel.ToList())
                    if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                        hotelCodeList.Add(new Option { Title = result.wEName, Key = result.wCName.ToString() });
                    } else {
                        hotelCodeList.Add(new Option { Title = result.wCName, Key = result.wCName.ToString() });
                    }
            }*/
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
