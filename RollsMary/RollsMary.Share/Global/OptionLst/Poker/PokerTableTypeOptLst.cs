using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerTableTypeOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerTableTypeOptLst() {

            __lst.Add(new Option() { Key = "texas", Title = Lang.txtPokerTableType_Texas });
            __lst.Add(new Option() { Key = "PLO", Title = Lang.txtPokerTableType_PLO });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
