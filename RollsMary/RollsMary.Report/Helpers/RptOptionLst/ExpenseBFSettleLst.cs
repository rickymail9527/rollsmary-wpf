using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class ExpenseBFSettleLst : OptionLstBase {

        public ExpenseBFSettleLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = ExpenseBFSettleType.BF.ToString(), Title = Lang.txtArrRemainRecord });
                Options.Add(new Option() { Key = ExpenseBFSettleType.BFRTN.ToString(), Title = Lang.txtReRecord });
                Options.Add(new Option() { Key = ExpenseBFSettleType.CURRENT.ToString(), Title = Lang.txtTMthRecord });
            }
        }
    }
}