using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class UserStatusLst {
        private static List<Option> __lst = new List<Option>();

        static UserStatusLst() {
            __lst.Add(new Option() { Key = "ACTIVE", Title = Lang.typeStatus_A });
            __lst.Add(new Option() { Key = "SUSPEND", Title = Lang.typeStatus_T });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}