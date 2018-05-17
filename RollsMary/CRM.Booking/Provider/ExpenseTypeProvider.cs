using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using WpfControls.Editors;

namespace CRM.Booking.Provider {

    public class ExpenseTypeProvider : ISuggestionProvider {

        public ExpenseTypeProvider() {
            List<Option> _expenseList = new List<Option>();
            IBookingRepository _shareRepository = new BookingRepository();
            GetExpenseTypeRp _expenseType = _shareRepository.GetExpenseType(new GetExpenseTypeRt() { pName = null, pwCode = null, bPageSize = int.MaxValue, pwExpenseCategory = null, pStatus = "A", bIp = LoginInfo.wCurrentIp });

            List<GetExpenseType_BookingResult> _expenseTypeList = _expenseType.wLst.ToList();

            if (_expenseTypeList != null && _expenseTypeList.Count > 0) {
                foreach (GetExpenseType_BookingResult _result in _expenseTypeList.Where(obj => obj.wStatus == 'A'))
                    _expenseList.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.wCode.ToString() });
            }
            ExpenseTypeList = _expenseList.OrderBy(ob => ob.Key);
        }

        public ExpenseTypeProvider(IEnumerable<GetExpenseType_BookingResult> _expenseTypeLst) {
            if (_expenseTypeLst?.Count() > 0) {
                ExpenseTypeList = _expenseTypeLst.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode.ToString() }).OrderBy(item => item.Key);
            }
        }

        public IEnumerable GetSuggestions(string filter, string paramIn) {
            if (string.IsNullOrWhiteSpace(filter)) return ExpenseTypeList;
            return ExpenseTypeList?
                    .Where(dp => dp.Title.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0 || dp.Key.IndexOf(filter, StringComparison.OrdinalIgnoreCase) >= 0)
                    .ToList();
        }

        public IEnumerable<Option> ExpenseTypeList { get; set; }
    }
}