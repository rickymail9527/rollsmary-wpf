using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ForeignGameSiteOptLst : OptionLstBase {
        public ForeignGameSiteOptLst() {
        if (Options == null) {
                Options = new List<Option>();
                if (Share.Global.SysInfo.mLookup.Count > 0 && Options.Count == 0) {
                    Options = Func.Get_ValueSource("FOREIGNGAMESITE", false);
                }
                Options.Insert(0, new Option() { Key = "0", Title = string.Empty });
            }
       }
    }
}
