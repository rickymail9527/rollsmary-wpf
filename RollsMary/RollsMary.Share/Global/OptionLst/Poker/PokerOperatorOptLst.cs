using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerOperatorOptLst {

        private static List<Option> __lst = new List<Option>();


        static PokerOperatorOptLst() {
            __lst.Add(new Option() { Key = "OWNER", Title = Lang.AuthIdentityOWNER });
            __lst.Add(new Option() { Key = "BOSS", Title = Lang.txtMDBossTips });
            __lst.Add(new Option() { Key = "AUTH", Title = Lang.wAgentStaff });
        }

        public static List<Option> Options { get { return __lst; } }

    }
}
