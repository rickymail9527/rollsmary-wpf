using CRM.Master.MasterService;
using CRM.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Master.Provider {
    class LineGrpSuggestionProvider : ISuggestionProvider {
        private IMasterRepository __repository;
        public LineGrpSuggestionProvider() {
            __repository = new MasterRepository();
            ObservableCollection<Option> list = new ObservableCollection<Option>();
            GetCmpLineGrpRp _u = __repository.GetCmpLineGrp();
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                foreach (GetCompanyLineGrp_MasterResult result in _u.wLst) {
                    string name;

                    if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                        name = result.wLineGrpCompEName;
                        if (string.IsNullOrEmpty(name))
                            name = result.wLineGrpCompCName;
                    } else {
                        name = result.wLineGrpCompCName;
                        if (string.IsNullOrEmpty(name))
                            name = result.wLineGrpCompEName;
                    }

                    list.Add(new Option { Title = name, Key = result.RowID.ToString() });
                }
            }
            CompLineGrpLst = list;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return CompLineGrpLst;
            return CompLineGrpLst
                     .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                     .ToList();
        }

        public IEnumerable<Option> CompLineGrpLst { get; set; }
    }
}
