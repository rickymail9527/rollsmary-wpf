using RollsMary.Base.Helpers;
using RollsMary.Share.Resources;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ChipTypeLst : OptionLstBase {
        public ChipTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "A", Title = Lang.txtANumber });
                Options.Add(new Option() { Key = "B", Title = Lang.txtBNumber });
            }
        }
    }
}
