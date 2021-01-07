using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerPrivacyJoinOptLst {

        private static List<Option> __lst = new List<Option>();

        static PokerPrivacyJoinOptLst() {

            __lst.Add(new Option() { Key = "PUBLIC", Title = Lang.txtPokerPrivacy_PUBLIC });
            __lst.Add(new Option() { Key = "MEMBER", Title = Lang.txtPokerPrivacy_MEMBER });
            __lst.Add(new Option() { Key = "TEAM", Title = Lang.txtPokerPrivacy_TEAM });
            __lst.Add(new Option() { Key = "INVITED", Title = Lang.txtPokerPrivacy_INVITED });
        }


        public static List<Option> Options { get { return __lst; } }
    }
}
