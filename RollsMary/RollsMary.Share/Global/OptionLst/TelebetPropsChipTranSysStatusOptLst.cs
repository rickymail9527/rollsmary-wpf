using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelebetPropsChipTranSysStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static TelebetPropsChipTranSysStatusOptLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.txtRequest_2 });
            __lst.Add(new Option() { Key = "S", Title = Lang.global_txtSuccess });
            __lst.Add(new Option() { Key = "F", Title = Lang.txtReject });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}