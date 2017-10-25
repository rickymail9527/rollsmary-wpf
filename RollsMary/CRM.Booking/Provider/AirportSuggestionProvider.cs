using CRM.Share.Global;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    internal class AirportSuggestionProvider : ISuggestionProvider {
        //private IBookingRepository __bookingRepository;

        public AirportSuggestionProvider() {
            //__bookingRepository = new BookingRepository();
            //GetAirportListForBookingRp _u = __bookingRepository.GetAirportList(new GetAirportListForBookingRt());
            var _u = Common.AirportList;
            ObservableCollection<Option> _airportLst = new ObservableCollection<Option>();
            _airportLst.Add(new Option { Title = string.Empty, Key = " " });
            //if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
            if (_u != null && _u.wRecordCount > 0) {
                foreach (var result in _u.wLst.Where(obj => obj.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && obj.wStatus != 'T'))
                    _airportLst.Add(new Option { Title = result.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? result.wCName : result.wEName) + ", " + result.wCity.Trim(), Key = result.RowID.ToString() });
            }
            AirportList = _airportLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return AirportList;

            return AirportList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> AirportList { get; set; }
    }
}