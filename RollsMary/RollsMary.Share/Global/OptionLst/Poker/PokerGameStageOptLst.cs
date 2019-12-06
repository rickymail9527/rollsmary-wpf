using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerGameStageOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstall = new List<Option>();


        static PokerGameStageOptLst() {

            __lst.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerStage_PENDING });
            __lst.Add(new Option() { Key = "OPEN", Title = Lang.txtPokerStage_OPEN });
            __lst.Add(new Option() { Key = "FINISHED", Title = Lang.txtPokerStage_FINISHED });
            __lst.Add(new Option() { Key = "TERM", Title = Lang.txtPokerStage_TERM });
            __lst.Add(new Option() { Key = "DEMAND", Title = Lang.txtPokerStage_DEMAND });

            __lstall.Add(new Option() { Key = "", Title = Lang.All });
            __lstall.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerStage_PENDING });
            __lstall.Add(new Option() { Key = "OPEN", Title = Lang.txtPokerStage_OPEN });
            __lstall.Add(new Option() { Key = "FINISHED", Title = Lang.txtPokerStage_FINISHED });
            __lstall.Add(new Option() { Key = "TERM", Title = Lang.txtPokerStage_TERM });
            __lst.Add(new Option() { Key = "DEMAND", Title = Lang.txtPokerStage_DEMAND });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_all { get { return __lstall; } }
    }
}
