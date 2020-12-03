using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerAgentRollOptLst {
        private static List<Option> __lst = new List<Option>();

        static PokerAgentRollOptLst() {
            __lst.Add(new Option() { Key = "FUND_IN", Title = Lang.txtPokerRollFundIn, wDescr = Lang.txtTotalPokerFundInAmt10k });
            __lst.Add(new Option() { Key = "FUND_OUT", Title = Lang.txtPokerRollFundOut, wDescr = Lang.txtTotalPokerFundOutAmt10k });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
