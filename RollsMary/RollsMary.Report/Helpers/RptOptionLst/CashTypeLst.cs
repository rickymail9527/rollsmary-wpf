using RollsMary.Base.Helpers;
using RollsMary.Base.Model;
using RollsMary.Report.Helpers.RptOptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CashTypeLst : OptionLstBase {

        public CashTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "CH", Title = Lang.global_optCashType_CH });
                Options.Add(new Option() { Key = "IOU", Title = Lang.global_optCashType_IOU });
            }
        }
    }
}