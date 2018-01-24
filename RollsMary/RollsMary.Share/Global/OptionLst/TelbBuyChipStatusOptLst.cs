using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbBuyChipStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static TelbBuyChipStatusOptLst() {
            __lst.Add(new Option() { Key = "I", Title = Lang.global_MsgInfoTelbProcessing });
            __lst.Add(new Option() { Key = "S", Title = Lang.txtSMSStatus_C1 });
            __lst.Add(new Option() { Key = "F", Title = Lang.txtSMSStatus_F });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}