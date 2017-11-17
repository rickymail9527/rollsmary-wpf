using RollsMary.Base.Helpers;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CCShowSubLevelRadioLst : OptionLstBase {
        public CCShowSubLevelRadioLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "N", Title = Lang.global_txtStanda });
                Options.Add(new Option() { Key = "Y", Title = Lang.txtUnderAgent });
                Options.Add(new Option() { Key = "D", Title = Lang.global_txtDirectLoan });
            }
        }
    }
}