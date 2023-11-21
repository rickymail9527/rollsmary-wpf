using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentFollowMainInChargeOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDAgentFollowMainInChargeOptLst() {
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtMain });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtSecondary });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}