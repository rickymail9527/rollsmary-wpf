using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelebetPropsChipTranResponseStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static TelebetPropsChipTranResponseStatusOptLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.txt_CallOut_non });
            __lst.Add(new Option() { Key = "S", Title = Lang.txt_CallOut_success });
            __lst.Add(new Option() { Key = "F", Title = Lang.txt_CallOut_fail });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}