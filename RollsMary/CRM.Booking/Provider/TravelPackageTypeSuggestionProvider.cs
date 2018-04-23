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
    public class TravelPackageTypeSuggestionProvider : ISuggestionProvider {
        private static IEnumerable<Option> __travelPackageTypeLst;
        public void LoadData() {
            var repository = new BookingRepository();
            var list = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            var rsponse = repository.GetTravelPackageTypeLst(new GetTravelPackageTypeLstRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageSize = int.MaxValue, bPageNum = 1, bIp = LoginInfo.wCurrentIp });
            if (rsponse?.msg == "OK" && rsponse.wLst?.Length > 0) {
                foreach (var item in rsponse.wLst)
                    list.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }

            __travelPackageTypeLst = list;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __travelPackageTypeLst;

            return __travelPackageTypeLst
                    ?.Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }
    }
}