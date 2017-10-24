using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCardCreditTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentCardCreditTypeLst() {
            __lst.Add(new Option() { Key = "NONE", Title = Lang.wAgentCardCreditTypeNone });
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.wAgentCardCreditTypeShare });
            __lst.Add(new Option() { Key = "SOLE", Title = Lang.wAgentCardCreditTypeSole });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}