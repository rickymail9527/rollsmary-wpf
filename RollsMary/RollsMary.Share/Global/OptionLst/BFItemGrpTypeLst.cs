using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class BFItemGrpTypeLst {
        private static List<Option> __lst = new List<Option>();

        static BFItemGrpTypeLst() {
            __lst.Add(new Option() { Key = "BFEXP", Title = Lang.global_txtExpenseAmt });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}
