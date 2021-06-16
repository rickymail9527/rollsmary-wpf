using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ApprovStatusLst {
        private static List<Option> __lst;

        public static void ReLoadOptons() {
            __lst = null;
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "A", Title = Lang.BonusPointStatusA });
            __lst.Add(new Option() { Key = "N", Title = Lang.BonusPointStatusN });
        }
        public static List<Option> Options {
            get {
                if (__lst == null) ReLoadOptons();
                return __lst;
            }
        }
    }
}
