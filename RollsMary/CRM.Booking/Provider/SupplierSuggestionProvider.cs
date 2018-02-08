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

    public class SupplierSuggestionProvider : ISuggestionProvider {

        public SupplierSuggestionProvider() {
            var repository = new BookingRepository();
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            var rsponse = repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
            if (rsponse.msg.Equals("OK") && rsponse.wRecordCount > 0) {
                foreach (var item in rsponse.wLst.Where(obj => obj.wIsTourGuide == 'Y'))
                    travelAgencyList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }
            SupplierLst = travelAgencyList;
        }

        public SupplierSuggestionProvider(IEnumerable<Option> _supplierLst) {
            this.SupplierLst = _supplierLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;

            return SupplierLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> SupplierLst { get; set; }
    }
}