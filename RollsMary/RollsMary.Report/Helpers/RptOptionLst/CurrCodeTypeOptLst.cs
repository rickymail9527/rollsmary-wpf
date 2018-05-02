using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CurrCodeTypeOptLst : OptionLstBase {
        public CurrCodeTypeOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "S", Title = Lang.txtSettleCurrCode });
                Options.Add(new Option() { Key = "C", Title = Lang.txtTableCapitalCurrCode });
                Options.Add(new Option() { Key = "A", Title = Lang.btnShowAll });
            }
        }
    }
}
