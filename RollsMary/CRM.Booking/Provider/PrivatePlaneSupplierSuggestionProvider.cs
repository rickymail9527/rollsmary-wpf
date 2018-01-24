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

    internal class PrivatePlaneSupplierSuggestionProvider : ISuggestionProvider {

        public PrivatePlaneSupplierSuggestionProvider() {
            var repository = new BookingRepository();

            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>(
            SysInfo.mCRMDBLookup.Where(q => q.wType == "SUPPLIER").Select(q => new Option() {
                Key = q.wCode,
                Title = q.wCode + " - " + q.wTitle
            }).ToList());

            //var rsponse = repository.GetTravelAgencyList(new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
            //if (rsponse.msg.Equals("OK") && rsponse.wRecordCount > 0) {
            //    foreach (var item in rsponse.wLst.Where(obj => obj.wIsPrivatePlane == 'Y'))
            //        travelAgencyList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            //}
            SupplierLst = travelAgencyList;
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