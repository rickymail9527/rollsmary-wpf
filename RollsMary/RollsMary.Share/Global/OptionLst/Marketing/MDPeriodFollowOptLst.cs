using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {

    public class MDPeriodFollowOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDPeriodFollowOptLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtTrue });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtFalse });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}