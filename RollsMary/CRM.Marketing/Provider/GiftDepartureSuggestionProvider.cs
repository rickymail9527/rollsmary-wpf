using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using WpfControls.Editors;

namespace CRM.Marketing.Provider {
    public class GiftDepartureSuggestionProvider : ISuggestionProvider {
        public GiftDepartureSuggestionProvider() {
            this.LoadData();

        }
        private async void LoadData() {
            var _departmentList = new List<Option>();
            await Task.Factory.StartNew(() => {
                if (RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCRMCode?.Count > 0)
                    _departmentList.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCRMCode.Select(result => new Option { Title = result.Title, Key = result.Key.ToString() }));
            });

            DepartmentLst = _departmentList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return DepartmentLst;

            return DepartmentLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> DepartmentLst { get; set; }
    }
}
