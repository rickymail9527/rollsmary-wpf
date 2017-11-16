using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class CurrCodeLst : OptionLstBase {
        public CurrCodeLst() {
            if (Options == null) {
                Options = Share.Global.OptionLst.CurrCodeLst.OptionsAll;
            }
        }
    }
}
