using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class HotelSuggestionProvider : ISuggestionProvider {
        public IEnumerable<Option> HotelLst { get; set; }

        public HotelSuggestionProvider() {
            var repository = new BookingRepository();

            var request = new GetHotelRt() {
                pStatus = 'A',
                pwLangCd = LoginInfo.wUsrSysLang,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var response = repository.GetHotel(request);
            if (response.msg == "OK") {
                if (response.wRecordCount > 0) {
                    ObservableCollection<Option> _hotelLst = new ObservableCollection<Option>();
                    _hotelLst.Add(new Option { Title = string.Empty, Key = " " });
                    foreach (GetHotel_BookingResult _hotel in response.wLst)
                        _hotelLst.Add(new Option { Title = _hotel.wCode + " - " + _hotel.wName, Key = _hotel.wRegionCode.ToUpper().Trim() });

                    HotelLst = _hotelLst;
                }
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            paramIn = string.IsNullOrWhiteSpace(paramIn) ? string.Empty : paramIn.ToUpper().Trim();

            if (string.IsNullOrWhiteSpace(filter)) return HotelLst.Where(rg => rg.Key == paramIn);

            return HotelLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .Where(rg => rg.Key == paramIn)
                    .ToList();
        }
    }
}