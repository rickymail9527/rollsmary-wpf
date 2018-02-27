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

    internal class ShowSuggestionProvider : ISuggestionProvider {

        public ShowSuggestionProvider() {
            var repository = new BookingRepository();
            var _rt = new GetShowRt() {
                pwName = "",
                pwStatus = "A",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pLangcd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            ObservableCollection<Option> showList = new ObservableCollection<Option>();
            GetShowRp response = repository.GetShow(_rt);
            if (response.msg == "OK") {
                foreach (var item in response.wLst) {
                    showList.Add(new Option { Title = item.wName, Key = item.RowID.ToString() });
                }
            }
            ShowLst = showList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ShowLst;

            return ShowLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> ShowLst { get; set; }
    }
}