using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class ItemCategorySuggestionProvider : ISuggestionProvider {
        private IEnumerable<Option> __itemCategory;
        public async void LoadData() {

            var _repository = new InventoryRepository();
            ObservableCollection<Option> _lst = new ObservableCollection<Option>();
            GetItemCategoryLstRp _rp = await Task.Factory.StartNew(() => _repository.GetItemCategoryLst(new GetItemCategoryLstRt() {
                pName = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            }));
            if (_rp != null && _rp.wLst?.Length > 0)
                _lst.AddRange(_rp.wLst.Where(q => q.wStatus == 'A' || q.RowID == 0).Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
            __itemCategory = _lst;
        }
        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return __itemCategory;

            return __itemCategory?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0);
        }


    }
}
