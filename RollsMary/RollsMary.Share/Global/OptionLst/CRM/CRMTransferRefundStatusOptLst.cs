using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMTransferRefundStatusOptLst {
        private static List<Option> __lst = new List<Option>();

        static CRMTransferRefundStatusOptLst() {
            __lst.Add(new Option() { Key = "P", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundStatus_P });
            __lst.Add(new Option() { Key = "A", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundStatus_A });
            __lst.Add(new Option() { Key = "C", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundStatus_C });
            __lst.Add(new Option() { Key = "D", Title = RollsMary.Share.Resources.Lang.txtCRMTransferRefundStatus_D });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}