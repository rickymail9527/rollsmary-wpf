using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentFollowStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDAgentFollowStatusOptLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.statusActive });
            __lst.Add(new Option() { Key = "T", Title = Lang.global_btnStop });
            __lst.Add(new Option() { Key = "P", Title = Lang.txtWaitForApprove });
            //__lst.Add(new Option() { Key = "C", Title = Lang.global_txtComplete });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}