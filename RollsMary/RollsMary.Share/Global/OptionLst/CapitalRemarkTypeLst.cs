using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CapitalRemarkTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CapitalRemarkTypeLst() {
            __lst.Add(new Option() { Key = "M", Title = "M" });
            __lst.Add(new Option() { Key = "MM", Title = "MM" });
            __lst.Add(new Option() { Key = "CMM", Title = Lang.txtCapitalRemark_CMM });
            __lst.Add(new Option() { Key = "SM", Title = Lang.txtCapitalRemark_StoreM });
            __lst.Add(new Option() { Key = "C", Title = "C" });
            __lst.Add(new Option() { Key = "WC", Title = "WC" });
            __lst.Add(new Option() { Key = "CC", Title = Lang.txtCapitalRemark_CardC });
            __lst.Add(new Option() { Key = "CA", Title = Lang.txtCapitalRemark_Cash });
            __lst.Add(new Option() { Key = "CH", Title = Lang.txtCapitalRemark_Chip });
            __lst.Add(new Option() { Key = "CCRD", Title = Lang.txtCapitalRemark_CreditCard });
            __lst.Add(new Option() { Key = "WKC", Title = Lang.txtCapitalRemarkType_WorkCash });
            __lst.Add(new Option() { Key = "WKM", Title = Lang.txtCapitalRemarkType_WorkM });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}