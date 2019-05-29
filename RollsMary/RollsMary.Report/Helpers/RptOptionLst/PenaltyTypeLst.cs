using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class PenaltyTypeLst : OptionLstBase {
        public PenaltyTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "IOU", Title = Lang.txtShowPenaltyIOU });
                Options.Add(new Option() { Key = "F", Title = Lang.global_txtForeign });
                Options.Add(new Option() { Key = "Y", Title = Lang.global_txtOperate });
            }
        }
    }
}