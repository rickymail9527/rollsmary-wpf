using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerAgentRecStageOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerAgentRecStageOptLst() {

            __lst.Add(new Option() { Key = "Y", Title = Lang.typeStatus_ACTIVE });
            __lst.Add(new Option() { Key = "N", Title = Lang.typeStatus_EXPIRED });

            __lstall.Add(new Option() { Key = "", Title = Lang.All });
            __lstall.Add(new Option() { Key = "Y", Title = Lang.typeStatus_ACTIVE });
            __lstall.Add(new Option() { Key = "N", Title = Lang.typeStatus_EXPIRED });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_all { get { return __lstall; } }
    }
}
