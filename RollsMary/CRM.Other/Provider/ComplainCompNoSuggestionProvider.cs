using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Other.Provider {
    public class ComplainCompNoSuggestionProvider : ISuggestionProvider {
        public ComplainCompNoSuggestionProvider() {
            ObservableCollection<Option> strList = new ObservableCollection<Option>();
            strList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                    if (result.wCageCodeIn != null) {
                        if (LoginInfo.wUsrSysLang.ToLower().Equals("en-gb")) {
                            strList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            strList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                    }
            }
            ComplainCompNoLst = strList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ComplainCompNoLst;

            return ComplainCompNoLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> ComplainCompNoLst { get; set; }
    }
}
