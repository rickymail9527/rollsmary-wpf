using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentFollowApproveStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDAgentFollowApproveStatusOptLst() {
            __lst.Add(new Option() { Key = "S", Title = Lang.txtApproved });
            __lst.Add(new Option() { Key = "R", Title = Lang.txtReject });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}