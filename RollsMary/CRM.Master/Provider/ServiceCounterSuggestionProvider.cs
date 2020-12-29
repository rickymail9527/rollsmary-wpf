using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class ServiceCounterSuggestionProvider : ISuggestionProvider {
        public ServiceCounterSuggestionProvider() {
            ObservableCollection<Option> ServiceCounterList = new ObservableCollection<Option>();
            ServiceCounterList.Add(new Option { Title = string.Empty, Key = " " });
            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel item in SysInfo.mServiceCounter) {
                    ServiceCounterList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
            }
            ServiceCounterLst = ServiceCounterList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ServiceCounterLst;
            return ServiceCounterLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> ServiceCounterLst { get; set; }
    }
}
