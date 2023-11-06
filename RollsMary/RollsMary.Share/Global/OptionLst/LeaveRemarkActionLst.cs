using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LeaveRemarkActionLst {
        private static List<Option> __lst = new List<Option>();

        static LeaveRemarkActionLst() {
            __lst.Add(new Option() { Key = "R", Title = Lang.btnLeaveRemarkReturn });
            __lst.Add(new Option() { Key = "D", Title = Lang.btnLeaveRemarkDeposit });
            __lst.Add(new Option() { Key = "T", Title = Lang.btnLeaveRemarkTake });
            __lst.Add(new Option() { Key = "K", Title = Lang.txtLeaveRemarkAction_K });
            __lst.Add(new Option() { Key = "TIP", Title = Lang.txtLeaveRemarkType_Tip });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtLeaveRemarkAction_S, IsEnabled = false });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}