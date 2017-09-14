using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Share.Provider {

    public class ExpenseTypeSuggestionProvider : ISuggestionProvider {
        private IShareRepository __repository;

        public ExpenseTypeSuggestionProvider() {
            __repository = new ShareRepository();

            ObservableCollection<Option> expenseTypeList = new ObservableCollection<Option>();
            GetExpenseType_ShareRp expenseType = __repository.GetExpenseType(new GetExpenseType_ShareRt() { pName = null, pwCode = null, bPageSize = int.MaxValue, pwExpenseCategory = null, pStatus = "A" });
            expenseTypeList.Add(new Option { Title = string.Empty, Key = "0" });
            if (expenseType.msg.Equals("OK") && expenseType.wRecordCount > 0) {
                foreach (GetExpenseType_ShareResult result in expenseType.wLst) {
                    expenseTypeList.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
            }
            ExpenseTypeLst = expenseTypeList;
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ExpenseTypeLst;
            return ExpenseTypeLst
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> ExpenseTypeLst { get; set; }
    }
}