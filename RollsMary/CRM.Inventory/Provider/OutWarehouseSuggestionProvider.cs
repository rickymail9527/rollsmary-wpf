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
    class OutWarehouseSuggestionProvider : ISuggestionProvider {
        private IInventoryRepository _repository;
        public OutWarehouseSuggestionProvider() {
            _repository = new InventoryRepository();
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetWarehouseLstRp _rp = _repository.GetWarehouseLst(new GetWarehouseLstRt() { pRowID = 0, pName = string.Empty, pDepartmentCode = string.Empty, pCounterRid = 0, pIsDefault = ' ', pWarehouseRidXML = null, pStatus = ' ', pPageNum = 1, pPageSize = 99999, bIp = LoginInfo.wCurrentIp });
            if (_rp != null && _rp.wLst.Count() > 0) {
                foreach (GetWarehouseLstResult result in _rp.wLst.Where(q => q.wStatus == 'A').ToList())
                    _lst.Add(new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? result.wCName : result.wEName), Key = result.RowID.ToString() });
            }
            OutWarehouseLst = _lst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return OutWarehouseLst;

            return OutWarehouseLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> OutWarehouseLst { get; set; }
    }
}
