using RollsMary.Base.Model;
using RollsMary.Report.Helpers.RptOptionLst;
using RollsMary.Share.Resources;
using RollsMary.Share.Models;

using System.Collections.Generic;
using RollsMary.Share.Global;
using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class MarketLevelTypeOptLst : OptionLstBase {
        public MarketLevelTypeOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                if (Share.Global.SysInfo.mLookup.Count > 0 && Options.Count == 0) {
                    Options = Func.Get_ValueSource("MarketLevelType", false);
                }
            }
        }
    }
}
