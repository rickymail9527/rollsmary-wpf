using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class RegionMasterSuggestionProvider : ISuggestionProvider {
        public RegionMasterSuggestionProvider() {
            ObservableCollection<Option> regionList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "REGION").ToList())
                    regionList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wTitle.Trim(), Key = result.wCode });
            }
            RegionList = regionList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RegionList;
            return RegionList
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> RegionList { get; set; }
    }
}
