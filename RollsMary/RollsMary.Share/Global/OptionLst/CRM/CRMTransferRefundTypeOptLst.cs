using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMTransferRefundTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static CRMTransferRefundTypeOptLst() {
            __lst.Add(new Option() { Key = "USRFAIL", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundType_USRFAIL });
            __lst.Add(new Option() { Key = "REFUND", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundType_REFUND });
            __lst.Add(new Option() { Key = "CHANGE", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundType_CHANGE });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}