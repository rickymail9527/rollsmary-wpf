using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class ItemSuggestionProvider : ISuggestionProvider {
        public ItemSuggestionProvider(IEnumerable<Option> itemLst) {
            this.ItemLst = itemLst;
        }
        public ItemSuggestionProvider() { }

        public void Load(string SelectedCategoryId) {
            if (SelectedCategoryId != "") {
                try {
                    ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                    var _repository = new InventoryRepository();
                    GetItemLstRt _rt = new GetItemLstRt() {
                        pName = "",
                        pIsSerialItem = ' ',
                        pStatus = ' ',
                        pBarcode = "",
                        pCategoryRid = Convert.ToInt64(SelectedCategoryId),
                        pPageNum = 1,
                        pPageSize = int.MaxValue,
                        bIp = LoginInfo.wCurrentIp
                    };
                    GetItemLstRp _rp = _repository.GetItemLst(_rt);
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        _lst.AddRange(_rp.wLst.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));
                        ItemLst = _lst;
                    } else {
                        ItemLst = null;
                    }
                } catch (Exception ex) {
                    ItemLst = null;
                }
            } else {
                ItemLst = null;
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ItemLst;

            if (ItemLst != null) {
                return ItemLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
            } else {
                return ItemLst = new List<Option>();
            }

        }

        public IEnumerable<Option> ItemLst { get; set; }
    }
}
