using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMStatusOptionLst {
        private static List<Option> __lst = new List<Option>();

        static CRMStatusOptionLst()
        {
            __lst.Add(new Option() { Key = "A", Title = "A" + " - " + RollsMary.Share.Resources.Lang.txtCRMActivate });
            __lst.Add(new Option() { Key = "T", Title = "T" + " - " + RollsMary.Share.Resources.Lang.txtCRMSuspend });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}