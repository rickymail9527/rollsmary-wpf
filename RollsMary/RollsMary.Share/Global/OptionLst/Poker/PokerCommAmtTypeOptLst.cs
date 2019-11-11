using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerCommAmtTypeOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerCommAmtTypeOptLst() {

            __lst.Add(new Option() { Key = "PokerCommAmt", Title = Lang.txtGetPokerCommAmt });
            //__lst.Add(new Option() { Key = "PokerProsCreditAmt", Title = Lang.txtGetPokerProsCreditAmt });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
