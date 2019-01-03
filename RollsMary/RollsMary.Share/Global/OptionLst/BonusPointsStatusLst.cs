using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class BonusPointsStatusLst {
        private static List<Option> __lst;

        public static void Reload(){
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "N", Title = Lang.BonusPointStatusN });
            __lst.Add(new Option() { Key = "C", Title = Lang.btnApprove });
            __lst.Add(new Option() { Key = "R", Title = Lang.BonusPointStatusR });
        }

        public static List<Option> Options {
            get {
                if (__lst == null) {
                    Reload();
                }
                return __lst;
            }
        }

    }
}
