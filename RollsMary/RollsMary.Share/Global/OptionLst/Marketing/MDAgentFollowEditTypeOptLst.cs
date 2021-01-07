using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentFollowEditTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDAgentFollowEditTypeOptLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "I", Title = Lang.global_New });
            __lst.Add(new Option() { Key = "U", Title = Lang.txtMDEdit });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtMDDelete });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}