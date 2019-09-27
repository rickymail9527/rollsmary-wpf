using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AppSIPStatusOptLst {
        public static List<Option> __lst = new List<Option>();
        static AppSIPStatusOptLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.txtAppSIPStatus_Active });
            __lst.Add(new Option() { Key = "I", Title = Lang.txtAppSIPStatus_InActive });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtAppSIPStatus_NotFound });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
