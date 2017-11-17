using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentMDTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentMDTypeLst() {
            __lst.Add(new Option() { Key = "EXCLUDE_AGENT", Title = Lang.txtEXCLUDE_AGENT });
            __lst.Add(new Option() { Key = "INCLUDE_AGENT", Title = Lang.txtINCLUDE_AGENT });
            __lst.Add(new Option() { Key = "EXCLUSE_LINE", Title = Lang.txtEXCLUSE_LINE });
            __lst.Add(new Option() { Key = "INCLUDE_LINE", Title = Lang.txtINCLUDE_LINE });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
