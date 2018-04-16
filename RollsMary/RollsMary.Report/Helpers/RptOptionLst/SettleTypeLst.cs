using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class SettleTypeLst : OptionLstBase {
        public SettleTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "MI", Title = Lang.txtMonSettle });
                Options.Add(new Option() { Key = "I", Title = Lang.txtQuickSettle });
            }
        }
    }
}
