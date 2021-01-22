using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerRecTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();
        private static List<Option> __lstV3 = new List<Option>();

        static PokerRecTypeOptLst() {
            __lst.Add(new Option() { Key = "FUND_IN", Title = Lang.txtPokerRecType_FundIn });
            __lst.Add(new Option() { Key = "FUND_OUT", Title = Lang.txtPokerRecType_FundOut });
            __lst.Add(new Option() { Key = "FILL", Title = Lang.txtPokerRecType_Fill });
            __lst.Add(new Option() { Key = "CREDIT", Title = Lang.txtPokerRecType_Credit });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
