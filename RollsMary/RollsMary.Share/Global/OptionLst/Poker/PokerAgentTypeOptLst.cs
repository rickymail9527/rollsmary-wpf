using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerAgentTypeOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerAgentTypeOptLst() {
            __lst.Add(new Option() { Key = "CUST", Title = Lang.txtPokerCust });
            __lst.Add(new Option() { Key = "WALKIN", Title = Lang.txtPokerWalkIn });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
