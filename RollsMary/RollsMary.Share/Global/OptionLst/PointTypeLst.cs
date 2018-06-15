using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PointTypeLst {
        private static List<Option> __lst = new List<Option>();

        static PointTypeLst() {
			__lst.Add(new Option() { Key = "NORMAL", Title = Lang.global_txtNormal });
			__lst.Add(new Option() { Key = "MTHINT_POINT", Title = Lang.wMthInterest });
			__lst.Add(new Option() { Key = "TELEBET_POINT", Title = Lang.global_txtTelB });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}