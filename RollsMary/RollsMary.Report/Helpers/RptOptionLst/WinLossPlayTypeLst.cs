using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class WinLossPlayTypeLst : OptionLstBase {
        public WinLossPlayTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "LIVE", Title = Lang.global_txtLive });
                Options.Add(new Option() { Key = "LIVE_RM", Title = Lang.global_txtOperate });
                //Options.Add(new Option() { Key = "TEL", Title = Lang.global_txtTelbDetail });
            }
        }
    }
}
