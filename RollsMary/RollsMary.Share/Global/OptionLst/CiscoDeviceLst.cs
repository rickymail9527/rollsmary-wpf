using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CiscoDeviceLst {
        private static List<Option> __lst = new List<Option>();

        static CiscoDeviceLst() {
            __lst.Add(new Option() { Key = "TEL", Title = Lang.global_txtTel });
            __lst.Add(new Option() { Key = "IPAD3BO", Title = Lang.txtIPAD3BO });
            __lst.Add(new Option() { Key = "SUN", Title = Lang.txtAppsPayAmt });
            __lst.Add(new Option() { Key = "PITPAD", Title = Lang.txtPITPAD });
        }

        public static List<Option> Options { get { return __lst; } }

    }
}