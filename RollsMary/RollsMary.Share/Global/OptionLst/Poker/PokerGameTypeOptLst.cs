using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerGameTypeOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerGameTypeOptLst() {

            __lst.Add(new Option() { Key = "DAILY", Title = Lang.txtPokerGameType_Daily });
            __lst.Add(new Option() { Key = "COMPETITION", Title = Lang.txtPokerGameType_Competition });


        }

        public static List<Option> Options { get { return __lst; } }
    }
}
