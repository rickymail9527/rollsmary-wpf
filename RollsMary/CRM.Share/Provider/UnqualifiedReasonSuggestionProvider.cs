using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class UnqualifiedReasonSuggestionProvider : ISuggestionProvider {

        public UnqualifiedReasonSuggestionProvider(IEnumerable<Option> resultlst) {
            this.UnqualifiedReasonLst = resultlst;
            //ObservableCollection<Option> _unqualifiedReasonLst = new ObservableCollection<Option>();
            //_unqualifiedReasonLst.Add(new Option { Title = string.Empty, Key = "" });
            //if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
            //    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_REASON").ToList())
            //        _unqualifiedReasonLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            //}
            //UnqualifiedReasonLst = _unqualifiedReasonLst;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return UnqualifiedReasonLst;

            if (UnqualifiedReasonLst != null) {
                return UnqualifiedReasonLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
            } else {
                return UnqualifiedReasonLst = new List<Option>();
            }

        }

        public IEnumerable<Option> UnqualifiedReasonLst { get; set; }
    }
}