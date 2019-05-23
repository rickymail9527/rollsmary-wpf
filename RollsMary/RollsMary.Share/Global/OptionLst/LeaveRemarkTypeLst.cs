using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LeaveRemarkTypeLst {
        private static List<Option> __lst = new List<Option>();

        static LeaveRemarkTypeLst() {
            __lst.Add(new Option() { Key = "M", Title = "M" });
            __lst.Add(new Option() { Key = "MM", Title = "MM" });
            __lst.Add(new Option() { Key = "CMM", Title = Lang.txtCapitalRemark_CMM });
            __lst.Add(new Option() { Key = "OM", Title = Lang.txtLeaveRemarkType_W });
            __lst.Add(new Option() { Key = "WC", Title = "WC" });
            __lst.Add(new Option() { Key = "CA", Title = Lang.txtCapitalRemark_Cash });
            __lst.Add(new Option() { Key = "CH", Title = Lang.txtCapitalRemark_Chip });
            __lst.Add(new Option() { Key = "WKC", Title = Lang.txtCapitalRemarkType_WorkCash });
            __lst.Add(new Option() { Key = "WKM", Title = Lang.txtCapitalRemarkType_WorkM });
            __lst.Add(new Option() { Key = "NIL", Title = Lang.global_txtEmptyString });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}