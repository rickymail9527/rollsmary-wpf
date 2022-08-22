using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RollingCentreSpecialSetTypeLst {
        private static List<Option> _lst = new List<Option>();

        static RollingCentreSpecialSetTypeLst() {
            _lst.Add(new Option() { Key = "EXCLUDE_AGENT", Title = Lang.txtEXCLUDE_AGENT });
            _lst.Add(new Option() { Key = "INCLUDE_AGENT", Title = Lang.txtINCLUDE_AGENT });
            _lst.Add(new Option() { Key = "EXCLUSE_LINE", Title = Lang.txtEXCLUSE_LINE });
            _lst.Add(new Option() { Key = "INCLUDE_LINE", Title = Lang.txtINCLUDE_LINE });
        }

        public static List<Option> Options { get { return _lst; } }

    }
}
