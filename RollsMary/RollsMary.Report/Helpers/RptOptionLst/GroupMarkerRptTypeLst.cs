using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    /// <summary>
    /// 團M報表類型
    /// </summary>
    public class GroupMarkerRptTypeLst : OptionLstBase {
        public GroupMarkerRptTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "DAY", Title = Lang.txtRptByDay });
                Options.Add(new Option() { Key = "WEEK", Title = Lang.txtRptByWeek });
                Options.Add(new Option() { Key = "MONTH", Title = Lang.txtRptByMonth });
            }
        }
    }
}