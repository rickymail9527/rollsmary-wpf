using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CreditTranTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreditTranTypeLst() {
            __lst.Add(new Option() { Key = "C", Title = Lang.txtCredit });
            __lst.Add(new Option() { Key = "U", Title = Lang.txtCreditAmtU });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtSO });
            __lst.Add(new Option() { Key = "P", Title = Lang.txtCapitalTranC });
            __lst.Add(new Option() { Key = "M", Title = Lang.txtCreditTypeMonRate });
            __lst.Add(new Option() { Key = "L", Title = Lang.txtCashMarker });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtSpecialMarker_Y });
            __lst.Add(new Option() { Key = "F", Title = Lang.txtSpecialMarker_F });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
