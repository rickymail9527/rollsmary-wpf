using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class ExpenseTypeProvider : ISuggestionProvider {

        public ExpenseTypeProvider() {
            List<Option> _expenseList = new List<Option>();
            IShareRepository _shareRepository = new ShareRepository();
            GetExpenseType_ShareRp _expenseType = _shareRepository.GetExpenseType(new GetExpenseType_ShareRt() { pName = null, pwCode = null, bPageSize = int.MaxValue, pwExpenseCategory = null, pStatus = "A" });

            List<GetExpenseType_ShareResult> _expenseTypeList = _expenseType.wLst.ToList();

            if (_expenseTypeList != null && _expenseTypeList.Count > 0) {
                foreach (GetExpenseType_ShareResult _result in _expenseTypeList.Where(obj => obj.wStatus == 'A'))
                    _expenseList.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.wCode.ToString() });
            }
            ExpenseTypeList = _expenseList.OrderBy(ob => ob.Key);
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ExpenseTypeList;
            return ExpenseTypeList
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> ExpenseTypeList { get; set; }
    }
}