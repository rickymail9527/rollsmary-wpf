using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentDtlActionTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static AgentDtlActionTypeOptLst() {
            __lst.Add(new Option() { Key = "EDIT", Title = Lang.txtAgentDtlUpdateType_Edit });
            __lst.Add(new Option() { Key = "INSERT", Title = Lang.txtAgentDtlUpdateType_Insert });
            __lst.Add(new Option() { Key = "DELETE", Title = Lang.txtAgentDtlUpdateType_Delete });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
