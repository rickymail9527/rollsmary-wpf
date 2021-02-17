using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class IncludeOthLineLst : OptionLstBase {
        public IncludeOthLineLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "N", Title = Lang.txtNotAbroad });
                Options.Add(new Option() { Key = "T", Title = Lang.txtAbroad });
            }
        }
    }
}