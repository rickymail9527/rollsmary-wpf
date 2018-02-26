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

    internal class PickupServiceSupplierSuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> __supplierLst { get; set; }
        public void LoadData() {
            var repository = new BookingRepository();
            var travelAgencyList = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };
            var rsponse = repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp });
            if (rsponse?.msg == "OK" && rsponse.wLst?.Length > 0) {
                foreach (var item in rsponse.wLst.Where(obj => obj.wIsPickup == 'Y'))
                    travelAgencyList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }
            __supplierLst = travelAgencyList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __supplierLst;

            return __supplierLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }


    }
}