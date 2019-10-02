using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDAgentFollowRecordTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static MDAgentFollowRecordTypeOptLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.All });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtMDEdited });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtMDNotEdit });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}