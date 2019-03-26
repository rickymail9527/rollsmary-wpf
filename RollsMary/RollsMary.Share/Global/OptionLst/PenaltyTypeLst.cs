using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PenaltyTypeLst {
        private static List<Option> __lst = new List<Option>();

        static PenaltyTypeLst() {
            __lst.Add(new Option() { Key = "IOU", Title = Lang.typeCashType_IOU });
            __lst.Add(new Option() { Key = "F", Title = Lang.global_txtForeign });
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtOperate });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}