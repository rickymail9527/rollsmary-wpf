using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class PenaltyTypeLst_DICJ : OptionLstBase {
        public PenaltyTypeLst_DICJ() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "IOU", Title = Lang.txtShowPenaltyIOU });
                Options.Add(new Option() { Key = "Y", Title = Lang.global_txtOperate });
            }
        }
    }
}