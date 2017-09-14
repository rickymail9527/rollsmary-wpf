using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class RestaurantOptionProvider : ISuggestionProvider {

        static RestaurantOptionProvider() {
            List<Option> _restaurantList = new List<Option>();

            IShareRepository _shareRepository = new ShareRepository();
            GetRestaurantSettings_ShareRp _restaurantRp = _shareRepository.GetRestaurantSetting(new GetRestaurantSettings_ShareRt() {
                pStatus = "A",
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue
            });

            List<GetRestaurantSettings_ShareResult> _restaurantTypeList = _restaurantRp.wLst.ToList();

            if (_restaurantTypeList != null && _restaurantTypeList.Count > 0) {
                foreach (GetRestaurantSettings_ShareResult _result in _restaurantTypeList)
                    _restaurantList.Add(new Option { Title = _result.wName, Key = _result.RowID.ToString() });
            }
            RestaurantTypeList = _restaurantList.OrderBy(ob => ob.Key);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RestaurantTypeList;
            return RestaurantTypeList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public static IEnumerable<Option> RestaurantTypeList { get; set; }
    }
}