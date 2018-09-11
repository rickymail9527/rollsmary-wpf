using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class RptMemberTypeLst : OptionLstBase {
        public RptMemberTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = VIPInOutType.ALL.ToString(), Title = Lang.txtMemberAll });
                Options.Add(new Option() { Key = VIPInOutType.VVIP.ToString(), Title = Lang.txtVVIP });
                Options.Add(new Option() { Key = VIPInOutType.VIP.ToString(), Title = Lang.txtVIP });
            }
        }
    }
}
