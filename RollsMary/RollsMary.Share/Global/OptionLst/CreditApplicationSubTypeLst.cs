using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class CreditApplicationSubTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreditApplicationSubTypeLst() {
            __lst.Add(new Option() { Key = "CIOU", Title = Lang.txtCreditCapital });
            __lst.Add(new Option() { Key = "IOU", Title = "IOU" });
            __lst.Add(new Option() { Key = "CREDIT", Title = Lang.txtCredit });
            __lst.Add(new Option() { Key = "FOREIGN", Title = Lang.txtForeign });
            __lst.Add(new Option() { Key = "OPERATE", Title = Lang.txtOperating });
            __lst.Add(new Option() { Key = "POKER", Title = Lang.txtCA_POKER });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
