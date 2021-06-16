using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class VendorNameSuggestionProvider : ISuggestionProvider {
        private IInventoryRepository _repository;
        public VendorNameSuggestionProvider() {
            _repository = new InventoryRepository();
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetVendorLstRp _rp = _repository.GetVendorLst(new GetVendorLstRt() { pName = "", pTel = "", pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetVendorLstResult result in _rp.wLst.Where(q => q.wStatus == 'A').ToList())
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
            }
            VendorLst = _lst;
        }

        public VendorNameSuggestionProvider(ObservableCollection<Option> _lst) {
            VendorLst = _lst;
        }


        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return VendorLst;

            return VendorLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> VendorLst { get; set; }
    }
}
