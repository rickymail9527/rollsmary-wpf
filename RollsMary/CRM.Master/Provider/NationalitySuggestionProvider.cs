using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    class NationalitySuggestionProvider: ISuggestionProvider {
        public NationalitySuggestionProvider() {
            ObservableCollection<Option> _nationalityList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "REGION").ToList())
                    _nationalityList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode });
            }
            NationalityList = _nationalityList;
        }      
      
        public IEnumerable GetSuggestions(string filter, string paramIn) {
           if (string.IsNullOrWhiteSpace(filter)) return NationalityList;
           return NationalityList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> NationalityList { get; set; }
    }
}
