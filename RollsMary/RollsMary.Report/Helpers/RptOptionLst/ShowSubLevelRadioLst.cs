using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ShowSubLevelRadioLst : OptionLstBase {
        public ShowSubLevelRadioLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "N", Title = Lang.global_txtStanda });
                Options.Add(new Option() { Key = "Y", Title = Lang.txtUnderAgent });
            }
        }
    }
}