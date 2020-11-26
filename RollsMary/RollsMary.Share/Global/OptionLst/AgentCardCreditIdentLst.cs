using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCardCreditIdentLst {
        private static List<Option> __lst = new List<Option>();

        static AgentCardCreditIdentLst() {
            __lst.Add(new Option() { Key = "NONAUTH", Title = Lang.wAgentCardIdentTypeNonAuth });
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgentCardIdentTypeAgent });
            __lst.Add(new Option() { Key = "AUTH", Title = Lang.wAgentCardIdentTypeAuth });
            __lst.Add(new Option() { Key = "BOSS", Title = Lang.wAgentCardIdentTypeBoss });
            __lst.Add(new Option() { Key = "CLIENT", Title = Lang.wAgentCardIdentTypeClient });
            __lst.Add(new Option() { Key = "MDBOSS", Title = Lang.wAgentCardIdentTypeMDBoss });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}