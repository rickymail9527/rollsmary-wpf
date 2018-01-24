using System.Collections.Generic;

using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class SettleInstantTypeLst {
        private static List<Option> __lst = new List<Option>();

        static SettleInstantTypeLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.wSettleTypeI });
            //__lst.Add(new Option() { Key = "MI", Title = Lang.wSettleTypeMI });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}