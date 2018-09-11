using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    /// <summary>
    /// 匯款類型
    /// </summary>
    public class RemittanceTransType : OptionLstBase {
        public RemittanceTransType() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "CS", Title = Lang.wRemittanceDeposit });
                Options.Add(new Option() { Key = "CR", Title = Lang.wRemittanceWithdraw });
            }
        }
    }
}