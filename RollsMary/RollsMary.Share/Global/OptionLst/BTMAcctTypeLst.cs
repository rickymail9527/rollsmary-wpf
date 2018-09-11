using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class BTMAcctTypeLst {
        private static List<Option> __lst = new List<Option>();

        static BTMAcctTypeLst() {
            __lst.Add(new Option() { Key = "0", Title = Lang.global_txtAgentCard_SC });
            __lst.Add(new Option() { Key = "1", Title = Lang.global_txtPokerKingCard });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}