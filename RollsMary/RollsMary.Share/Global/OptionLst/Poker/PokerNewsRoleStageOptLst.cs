using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerNewsRoleStageOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerNewsRoleStageOptLst() {

            __lst.Add(new Option() { Key = "PUBLIC", Title = Lang.txtPokerPrivacy_PUBLIC });
            __lst.Add(new Option() { Key = "MEMBER", Title = Lang.txtPokerPrivacy_MEMBER });
            __lst.Add(new Option() { Key = "TEAM", Title = Lang.txtPokerPrivacy_TEAM });
            __lst.Add(new Option() { Key = "INVITED", Title = Lang.txtPokerPrivacy_INVITED });

            __lstall.Add(new Option() { Key = "", Title = Lang.All });
            __lstall.Add(new Option() { Key = "PUBLIC", Title = Lang.txtPokerPrivacy_PUBLIC });
            __lstall.Add(new Option() { Key = "MEMBER", Title = Lang.txtPokerPrivacy_MEMBER });
            __lstall.Add(new Option() { Key = "TEAM", Title = Lang.txtPokerPrivacy_TEAM });
            __lstall.Add(new Option() { Key = "INVITED", Title = Lang.txtPokerPrivacy_INVITED });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_all { get { return __lstall; } }
    }
}
