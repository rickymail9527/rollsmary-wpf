using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RoleStatusLst {
        private static List<Option> __lst = new List<Option>();

        static RoleStatusLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.statusActive });
            __lst.Add(new Option() { Key = "T", Title = Lang.global_btnStop });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
