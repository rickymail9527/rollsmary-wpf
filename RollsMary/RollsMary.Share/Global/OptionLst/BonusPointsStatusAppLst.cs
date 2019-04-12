using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class BonusPointsStatusAppLst {
        private static List<Option> __lst;

        private static void Reload(){
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "N", Title = Lang.BonusPointStatusN });
            __lst.Add(new Option() { Key = "A", Title = Lang.BonusPointStatusA });
        }

        public static List<Option> Options {
            get {
                if (__lst == null) Reload();
                return __lst;
            }
        }

    }
}
