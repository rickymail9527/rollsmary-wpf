using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMVisaCardStatusLst {
        private static List<Option> __lst = new List<Option>();

        static BTMVisaCardStatusLst() {

            //I = 申請中, R =被拒絕, A =可使用, S =被冷結, C=被取消
            __lst.Add(new Option() { Key = "I", Title = Lang.Expense_txtBTMVisaCardStatus_I });
            __lst.Add(new Option() { Key = "R", Title = Lang.Expense_txtBTMVisaCardStatus_R });
            __lst.Add(new Option() { Key = "A", Title = Lang.Expense_txtBTMVisaCardStatus_A });
            __lst.Add(new Option() { Key = "S", Title = Lang.Expense_txtBTMVisaCardStatus_S });
            __lst.Add(new Option() { Key = "C", Title = Lang.Expense_txtBTMVisaCardStatus_C });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}