using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Report.Helpers.RptOptionLst {
    public class EasyBetStatusOptLst : OptionLstBase {
        public EasyBetStatusOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "O", Title = Lang.global_txtSettleStatusOutstanding });
                Options.Add(new Option() { Key = "C", Title = Lang.txtSettleStatusSettled });
            }
        }
    }
}
