using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class OperateExternalPeriodLst : OptionLstBase {

        public OperateExternalPeriodLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "DAY", Title = Lang.txtRptByDay });
                Options.Add(new Option() { Key = "WEEK", Title = Lang.txtRptByWeek });
                Options.Add(new Option() { Key = "MONTH", Title = Lang.txtRptByMonth });
            }
        }
    }
}