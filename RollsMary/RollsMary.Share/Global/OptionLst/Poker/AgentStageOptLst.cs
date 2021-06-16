using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class AgentStageOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lst_all = new List<Option>();
        private static List<Option> __lst_addCapital = new List<Option>();
        private static List<Option> __lst_addPlayer = new List<Option>();
        private static List<Option> __lst_PokerTranAgentRollStatus = new List<Option>();

        static AgentStageOptLst() {
            __lst.Add(new Option() { Key = "INVITE", Title = Lang.txtPokerAgentStage_INVITE });
            __lst.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerAgentStage_CONFIRM });
            __lst.Add(new Option() { Key = "ACTIVE", Title = Lang.txtPokerAgentStage_ACTIVE });
            __lst.Add(new Option() { Key = "TERM", Title = Lang.txtPokerAgentStage_CLOSED });
            __lst.Add(new Option() { Key = "DEMAND", Title = Lang.txtPokerStage_DEMAND });
            __lst.Add(new Option() { Key = "REJECT", Title = Lang.txtPokerAgentStage_REJECT });

            __lst_all.Add(new Option() { Key = "", Title = Lang.All });
            __lst_all.Add(new Option() { Key = "INVITE", Title = Lang.txtPokerAgentStage_INVITE });
            __lst_all.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerAgentStage_CONFIRM });
            __lst_all.Add(new Option() { Key = "ACTIVE", Title = Lang.txtPokerAgentStage_ACTIVE });
            __lst_all.Add(new Option() { Key = "TERM", Title = Lang.txtPokerAgentStage_CLOSED });
            __lst_all.Add(new Option() { Key = "DEMAND", Title = Lang.txtPokerStage_DEMAND });
            __lst_all.Add(new Option() { Key = "REJECT", Title = Lang.txtPokerAgentStage_REJECT });


            __lst_addCapital.Add(new Option() { Key = "INVITE", Title = Lang.txtPokerAgentStage_INVITE });
            __lst_addCapital.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerAgentStage_CONFIRM });
            __lst_addCapital.Add(new Option() { Key = "REJECT", Title = Lang.txtPokerAgentStage_REJECT });


            __lst_addPlayer.Add(new Option() { Key = "INVITE", Title = Lang.txtPokerAgentStage_INVITE });
            __lst_addPlayer.Add(new Option() { Key = "PENDING", Title = Lang.txtPokerAgentStage_CONFIRM });
            __lst_addPlayer.Add(new Option() { Key = "ACTIVE", Title = Lang.txtPokerAgentStage_ACTIVE });
            __lst_addPlayer.Add(new Option() { Key = "REJECT", Title = Lang.txtPokerAgentStage_REJECT });

            __lst_PokerTranAgentRollStatus.Add(new Option() { Key = "A", Title = Lang.txtPokerAgentStage_ACTIVE });
            __lst_PokerTranAgentRollStatus.Add(new Option() { Key = "T", Title = Lang.txtPokerAgentStage_CLOSED });
            __lst_PokerTranAgentRollStatus.Add(new Option() { Key = "S", Title = Lang.txtPokerAgentStage_CLOSED });
            __lst_PokerTranAgentRollStatus.Add(new Option() { Key = "N", Title = Lang.txtPokerAgentStage_Pending });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_all { get { return __lst_all; } }
        public static List<Option> Options_addCapital { get { return __lst_addCapital; } }
        public static List<Option> Options_addPlayer { get { return __lst_addPlayer; } }
        public static List<Option> Options_PokerTranAgentRollStatus { get { return __lst_PokerTranAgentRollStatus; } }
    }
}
