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

    internal class TravelPackageTypeSuggestionProvider : ISuggestionProvider {

        public TravelPackageTypeSuggestionProvider() {
            var respository = new BookingRepository();
            ObservableCollection<Option> List = new ObservableCollection<Option>();
            var response = respository.GetTravelPackageTypeLst(new GetTravelPackageTypeLstRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageSize = int.MaxValue, bPageNum = 1, bIp = LoginInfo.wCurrentIp });
            List.Add(new Option { Title = string.Empty, Key = string.Empty });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var result in response.wLst)
                    List.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            TravelPackageTypeLst = List;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return TravelPackageTypeLst;

            return TravelPackageTypeLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> TravelPackageTypeLst { get; set; }
    }
}