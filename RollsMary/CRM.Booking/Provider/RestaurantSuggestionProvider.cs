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

    internal class RestaurantSuggestionProvider : ISuggestionProvider {

        public RestaurantSuggestionProvider() {
            var repository = new BookingRepository();
            ObservableCollection<Option> restaurantLst = new ObservableCollection<Option>();
            var response = repository.GetRestaurantSetting(new GetRestaurantSettingsRt() { pLangCd = LoginInfo.wUsrSysLang, bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = 999, pStatus = "A", bIp = LoginInfo.wCurrentIp });
            restaurantLst.Add(new Option { Title = string.Empty, Key = " " });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var result in response.wLst) {
                    restaurantLst.Add(new Option { Title = result.wName, Key = result.RowID.ToString() });
                }
                RestaurantLst = restaurantLst;
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RestaurantLst;

            return RestaurantLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> RestaurantLst { get; set; }
    }
}