using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CounterBalTypeLst : OptionLstBase {

        public CounterBalTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                if (SysInfo.mLookup.Count > 0 && Options.Count == 0) {
                    Options = Func.Get_ValueSource("COUNTER_TYPE", false);
                }
            }
        }
    }
}
