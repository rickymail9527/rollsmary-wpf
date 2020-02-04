using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ShowSettleTypeLst : OptionLstBase {
        public ShowSettleTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                //ALL(累計罰息記錄)/BFMTH(前欠罰息記錄)/CURMTH(本月罰息記錄)
                Options.Add(new Option() { Key = "ALL", Title = Lang.txtTotalPenaltyRecord });
                Options.Add(new Option() { Key = "BFMTH", Title = Lang.txtBFPenaltyRecord });
                Options.Add(new Option() { Key = "CURMTH", Title = Lang.txtCurrPenaltyRecord });

            }
        }
    }
}