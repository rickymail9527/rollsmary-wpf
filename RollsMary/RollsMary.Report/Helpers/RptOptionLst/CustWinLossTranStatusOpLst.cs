using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CustWinLossTranStatusOpLst : OptionLstBase {
        public CustWinLossTranStatusOpLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "A", Title = Lang.All });
                Options.Add(new Option() { Key = "O", Title = Lang.txtOnSite });
                Options.Add(new Option() { Key = "C", Title = Lang.wStatusOperateExit });
            }
        }
    }
}
