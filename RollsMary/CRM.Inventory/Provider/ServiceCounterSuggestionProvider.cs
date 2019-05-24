using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {

    public class ServiceCounterSuggestionProvider : ISuggestionProvider {

        public ServiceCounterSuggestionProvider() {
            this.LoadData();
        }

        public void LoadData() {
            List<Option> _serviceCountList = new List<Option>();
            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel result in SysInfo.mServiceCounter.ToList())
                    _serviceCountList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wName.Trim(), Key = result.RowID.ToString() });
            }
            ServiceCounterList = _serviceCountList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ServiceCounterList;
            return ServiceCounterList
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> ServiceCounterList { get; set; }
    }
}