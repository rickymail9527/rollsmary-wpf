using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class wTeamStatusLst {
        private static List<Option> __lst;

        static wTeamStatusLst() {
            __lst = null;
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "A", Title = Lang.statusActive });
            __lst.Add(new Option() { Key = "S", Title = Lang.statusSuspend });
        }

        public static List<Option> Options {
            get {                
                return __lst;
            }
        }
    }
}