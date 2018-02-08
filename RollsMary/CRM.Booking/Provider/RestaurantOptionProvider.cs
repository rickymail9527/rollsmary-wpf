using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class RestaurantOptionProvider : ISuggestionProvider {

        public RestaurantOptionProvider() {
            List<Option> _restaurantList = new List<Option>();

            IBookingRepository _bookingRepository = new BookingRepository();
            GetRestaurantSettingsRp _restaurantRp = _bookingRepository.GetRestaurantSetting(new GetRestaurantSettingsRt() {
                pStatus = "A",
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            });

            List<GetRestaurantSettings_BookingResult> _restaurantTypeList = _restaurantRp.wLst.ToList();

            if (_restaurantTypeList != null && _restaurantTypeList.Count > 0) {
                foreach (GetRestaurantSettings_BookingResult _result in _restaurantTypeList)
                    _restaurantList.Add(new Option { Title = _result.wName, Key = _result.RowID.ToString() });
            }
            RestaurantTypeList = _restaurantList.OrderBy(ob => ob.Key);
        }

        public RestaurantOptionProvider(IEnumerable<GetRestaurantSettings_BookingResult> _restaurantLst) {
            if (_restaurantLst?.Count() > 0) {
                RestaurantTypeList = _restaurantLst.Select(item => new Option { Title = item.wName, Key = item.RowID.ToString() }).OrderBy(item => item.Key);
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RestaurantTypeList;
            return RestaurantTypeList?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> RestaurantTypeList { get; set; }
    }
}