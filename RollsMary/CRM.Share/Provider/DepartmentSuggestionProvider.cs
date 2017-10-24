using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class DepartmentSuggestionProvider : ISuggestionProvider {

        public DepartmentSuggestionProvider() {
            List<Option> _departmentList = new List<Option>();

            if (SysInfo.mServiceCounter != null && RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept.Count > 0) {
                foreach (Option result in RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept.ToList())
                    _departmentList.Add(new Option { Title = result.Key.Trim() + " - " + result.Title.Trim(), Key = result.Key.ToString() });
            }
            DepartmentList = _departmentList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return DepartmentList;
            return DepartmentList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> DepartmentList { get; set; }
    }
}