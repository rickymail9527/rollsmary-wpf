using RollsMary.Base.Helpers;
using RollsMary.Share.Models;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ShareGrpLst : OptionLstBase {
        public ShareGrpLst() {
            if (Options == null) {
                Options = new System.Collections.Generic.List<Option>();
                Options.Add(new Option() { Key = "XX", Title = "XX" });
                Options.Add(new Option() { Key = "ZZ", Title = "ZZ" });
                Options.Add(new Option() { Key = "JJ", Title = "JJ" });
                Options.Add(new Option() { Key = "EO", Title = "EO" });
            }
        }

    }
}
