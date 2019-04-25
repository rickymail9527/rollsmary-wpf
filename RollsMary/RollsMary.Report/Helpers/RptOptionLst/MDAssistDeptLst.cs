using System.Collections.Generic;
using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class MDAssistDeptLst : OptionLstBase {
        public MDAssistDeptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = ConstantString.CHECKBOXVALUE_N, Title = Lang.txtAll });
                Options.Add(new Option() { Key = ConstantString.CHECKBOXVALUE_Y, Title = Lang.txtMarketDept });
            }
        }
    }
}
