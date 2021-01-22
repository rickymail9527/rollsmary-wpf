using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ForeignGameTypeLst {
        private static List<Option> __lst = new List<Option>();

        static ForeignGameTypeLst() {
            __lst.Add(new Option() { Key = "CHECKIN", Title = Lang.txtForeignCapitalCheckInType });
            __lst.Add(new Option() { Key = "ROLLING", Title = Lang.txtForeignCapitalRollingType });
            __lst.Add(new Option() { Key = "CHECKIN_WL", Title = Lang.txtForeignCapitalCheckIn_WLType });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}