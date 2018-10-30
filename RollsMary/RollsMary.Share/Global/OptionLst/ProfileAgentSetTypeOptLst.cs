using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentSetTypeOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentSetTypeOptLst() {
            _lst.Add(new Option() { Key = "AGENT", Title = Lang.txtSelf });
            _lst.Add(new Option() { Key = "AGENTDN", Title = Lang.txtUnderAgent });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
