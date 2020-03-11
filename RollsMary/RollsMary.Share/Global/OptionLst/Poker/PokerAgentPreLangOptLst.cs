using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerAgentPreLangOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerAgentPreLangOptLst() {

            __lst.Add(new Option() { Key = "en_US", Title = Lang.en_US });
            __lst.Add(new Option() { Key = "zh_CN", Title = Lang.zh_CN });
            __lst.Add(new Option() { Key = "zh_TW", Title = Lang.zh_TW });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
