using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerTranTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();
        private static List<Option> __lstV3 = new List<Option>();

        static PokerTranTypeOptLst() {
            __lst.Add(new Option() { Key = "CR", Title = Lang.type_CR });
            __lst.Add(new Option() { Key = "CS", Title = Lang.type_CS });
        }

        public static List<Option> Options { get { return __lst; } }

    }
}
