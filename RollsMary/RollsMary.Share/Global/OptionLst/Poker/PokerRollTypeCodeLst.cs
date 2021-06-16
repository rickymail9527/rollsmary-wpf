using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerRollTypeCodeLst {
        private static List<Option> __lst = new List<Option>();

        static PokerRollTypeCodeLst() {
            __lst.Add(new Option() { Key = "C", Title = Lang.RollTypeCodeCash });
            __lst.Add(new Option() { Key = "I", Title = Lang.RollTypeCodeIOU });
        }

        public static List<Option> Options { get { return __lst; } }

    }
}
