using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class SettleStatusOptLst : OptionLstBase {
        public SettleStatusOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "O", Title = Lang.txtSettleStatusOutstanding });
                Options.Add(new Option() { Key = "S", Title = Lang.txtSettleStatusSettled });
            }
        }
    }
}
