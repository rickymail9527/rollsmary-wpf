using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class SupplierSuggestionProvider : ISuggestionProvider {
        private IShareRepository __shareRepository;

        public SupplierSuggestionProvider() {
            __shareRepository = new ShareRepository();
            ObservableCollection<Option> travelAgencyList = new ObservableCollection<Option>();
            GetTravelAgencyListForShare_ShareRp _u = __shareRepository.GetTravelAgencyListForShare(new GetTravelAgencyList_ShareRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang });
            travelAgencyList.Add(new Option { Title = string.Empty, Key = "0" });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetTravelAgencyListForShareResult result in _u.wLst)
                    travelAgencyList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
            }
            SupplierLst = travelAgencyList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return SupplierLst;
            return SupplierLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> SupplierLst { get; set; }
    }
}