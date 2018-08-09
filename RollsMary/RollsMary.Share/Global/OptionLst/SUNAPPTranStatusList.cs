using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SUNAPPTranStatusList {
        private static List<Option> __lst = new List<Option>();
        static SUNAPPTranStatusList() {
            __lst.Add(new Option() { Key = "C", Title = Lang.btnApprove });
            __lst.Add(new Option() { Key = "F", Title = Lang.global_txtCreditTranStatusC });
            __lst.Add(new Option() { Key = "O", Title = Lang.global_txtCreditTranStatusO });

        }

        public static List<Option> Options { get { return __lst; } }
    }


}
