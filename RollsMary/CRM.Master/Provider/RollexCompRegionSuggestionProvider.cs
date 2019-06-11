using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    public class RollexCompRegionSuggestionProvider : ISuggestionProvider {

        public RollexCompRegionSuggestionProvider() {
            ObservableCollection<Option> rollexCompNoList = new ObservableCollection<Option>();
            rollexCompNoList.Add(new Option { Title = string.Empty, Key = "0" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                    if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                        rollexCompNoList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                    } else {
                        rollexCompNoList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                    }
            }
            RollexCompNoLst = rollexCompNoList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return RollexCompNoLst;
            return RollexCompNoLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> RollexCompNoLst { get; set; }
    }
}
