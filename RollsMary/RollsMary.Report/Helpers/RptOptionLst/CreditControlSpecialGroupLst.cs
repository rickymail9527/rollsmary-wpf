using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class CreditControlSpecialGroupLst : OptionLstBase {

        public CreditControlSpecialGroupLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "WITHOUTRTN", Title = Lang.txt60DaysWithoutRtn });
                Options.Add(new Option() { Key = "OUTSTANDING", Title = Lang.txtOutStandingPenalty });
            }
        }
    }
}