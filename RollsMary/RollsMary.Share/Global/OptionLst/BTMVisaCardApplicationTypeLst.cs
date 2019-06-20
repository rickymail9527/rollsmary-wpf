using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMVisaCardApplicationTypeLst {
        private static List<Option> __lst = new List<Option>();

        static BTMVisaCardApplicationTypeLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.Expense_txtNewApply });
            __lst.Add(new Option() { Key = "C", Title = Lang.Expense_txtCreditChange });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}