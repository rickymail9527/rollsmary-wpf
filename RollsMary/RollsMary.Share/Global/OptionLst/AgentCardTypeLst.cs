using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCardTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentCardTypeLst() {
            __lst.Add(new Option() { Key = "3", Title = Lang.global_txtAgentCard_SC });
            __lst.Add(new Option() { Key = "6", Title = Lang.global_txtAgentCard_SCAdditonal });
            __lst.Add(new Option() { Key = "9", Title = Lang.global_txtAgentCard_Prepaid });
            __lst.Add(new Option() { Key = "29", Title = Lang.global_txtAgentCard_Elite });
            __lst.Add(new Option() { Key = "30", Title = Lang.global_txtAgentCard_ElitePotential });
            __lst.Add(new Option() { Key = "31", Title = Lang.global_txtAgentCard_EliteEmployee });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}