using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentTypeAccOptLst {
        private static List<Option> __lst = new List<Option>();
        static AgentTypeAccOptLst() {
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
            __lst.Add(new Option() { Key = "GAMBLER", Title = Lang.txtPlayer });
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.global_txtAgentTypeShare });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}
