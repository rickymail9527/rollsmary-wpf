using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Inventory.Provider {
    public class DeptSuggestionProvider : ISuggestionProvider {
        public DeptSuggestionProvider() {
         
        }
        public DeptSuggestionProvider(IEnumerable<Option> departmentLst) {
            this.DepartmentLst = departmentLst;
        }
        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return DepartmentLst;

            if (DepartmentLst != null) {
                return DepartmentLst
                   .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                   .ToList();
            } else {
                return DepartmentLst = new List<Option>();
            }
        }

        public IEnumerable<Option> DepartmentLst { get; set; }
    }
}
