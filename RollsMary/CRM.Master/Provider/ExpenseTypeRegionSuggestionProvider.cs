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
    public class ExpenseTypeRegionSuggestionProvider : ISuggestionProvider {
        private IMasterRepository _repository;
        public ExpenseTypeRegionSuggestionProvider() {
            _repository = new MasterRepository();
            ObservableCollection<GetExpenseType_MasterResult> ExpenseTypeResultData = new ObservableCollection<GetExpenseType_MasterResult>();
            GetExpenseTypeRp _u = _repository.GetExpenseType(new GetExpenseTypeRt { bPageSize = int.MaxValue, pwExpenseCategory = "", pwCode = "", pwName = "", pwStatus = ' ', bIp = LoginInfo.wCurrentIp });
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                ExpenseTypeResultData = new ObservableCollection<GetExpenseType_MasterResult>(_u.wLst);
                ObservableCollection<Option> expenseTypeLst = new ObservableCollection<Option>();
                foreach (GetExpenseType_MasterResult result in ExpenseTypeResultData.ToList())
                    expenseTypeLst.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                ExpenseTypeLst = expenseTypeLst;
            }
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
