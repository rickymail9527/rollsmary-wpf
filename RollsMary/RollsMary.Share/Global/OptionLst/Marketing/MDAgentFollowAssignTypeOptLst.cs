using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public static class MDAgentFollowAssignTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDAgentFollowAssignTypeOptLst() {
            __lst.Add(new Option() { Key = "FOLLOW", Title = Lang.txtNewFollow });
            __lst.Add(new Option() { Key = "ISCOMM", Title = Lang.txtIsComm });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
