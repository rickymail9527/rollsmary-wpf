using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class TelebetRequestStatus : OptionLstBase {
        public TelebetRequestStatus() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = " ", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "I", Title = Lang.global_btnAdd });
                Options.Add(new Option() { Key = "S", Title = Lang.global_txtSuccess });
                Options.Add(new Option() { Key = "F", Title = Lang.msgErrFail });
            }
        }
    }
}
