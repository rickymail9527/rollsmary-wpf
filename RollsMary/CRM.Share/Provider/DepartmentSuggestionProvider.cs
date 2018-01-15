using RollsMary.Share.Global;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class DepartmentSuggestionProvider : ISuggestionProvider {
        public DepartmentSuggestionProvider() {
            this.LoadData();
        }

        private async void LoadData() {
            var _departmentList = new List<Option>();
            await Task.Factory.StartNew(() => {
                if (SysInfo.mServiceCounter != null && DepartmentLst.OptionsForRealDept.Count > 0)
                    _departmentList.AddRange(DepartmentLst.OptionsForRealDept.Select(result => new Option { Title = result.Key.Trim() + " - " + result.Title.Trim(), Key = result.Key.ToString() }));
            });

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