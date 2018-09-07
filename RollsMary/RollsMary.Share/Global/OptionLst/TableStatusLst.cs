using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TableStatusLst {
        private static List<Option> __lst;

        public static void ReLoadOptons() {
            __lst = null;
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "O", Title = Lang.statusActive });
            __lst.Add(new Option() { Key = "C", Title = Lang.statusSuspend });
        }

        public static List<Option> Options {
            get {
                if (__lst == null) ReLoadOptons();
                return __lst;
            }
        }
    }
}