using CRM.Share.Global;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class AirportSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> AirportList;

        public AirportSuggestionProvider() {
            this.LoadData();
        }

        public async void LoadData() {
            var lst = await Task.Factory.StartNew(() => Common.GetAirportLst());
            List<Option> _airportLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (lst?.Count > 0) {
                foreach (var item in lst.Where(item => item.wLangCd.ToLower() == LoginInfo.wUsrSysLang.ToLower() && item.wStatus != 'T'))
                    _airportLst.Add(new Option { Title = item.wCode.Trim() + ", " + (LoginInfo.wUsrSysLang.ToLower().Equals("zh-tw") ? item.wCName : item.wEName) + ", " + item.wCity.Trim(), Key = item.RowID.ToString() });
            }

            AirportList = _airportLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return AirportList;

            return AirportList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}