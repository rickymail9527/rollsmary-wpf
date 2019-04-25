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
    public class HotelSuggestionProvider : ISuggestionProvider {
        public HotelSuggestionProvider() {
            var request = new GetHotelRt {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            var repository = new MasterRepository();
            var response = repository.GetHotel(request);

            var hotelList = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (response.msg.Equals("OK") && response.wLst?.Any() == true) {
                hotelList.AddRange(response.wLst.Select(item => new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() }));
            }
            HotelList = new ObservableCollection<Option>(hotelList.OrderBy(item => item.Title));
        }

        public HotelSuggestionProvider(IEnumerable<Option> _hotelLst) {
            this.HotelList = _hotelLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return HotelList;
            return HotelList?
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> HotelList { get; set; }
    }
}
