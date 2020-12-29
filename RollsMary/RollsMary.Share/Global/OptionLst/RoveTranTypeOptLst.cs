using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RoveTranTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RoveTranTypeOptLst() {
            __lst.Add(new Option() { Key = "CI", Title = Lang.txtWorking });//開工
            __lst.Add(new Option() { Key = "CO", Title = Lang.txtFinish });//完場
            __lst.Add(new Option() { Key = "RM", Title = Lang.txtReturnMarker });//回M
            __lst.Add(new Option() { Key = "CS", Title = Lang.txtDeposit });//存款
            __lst.Add(new Option() { Key = "CR", Title = Lang.txtWithdrawal });//取款

        }

        public static List<Option> Options { get { return __lst; } }
    }
}

