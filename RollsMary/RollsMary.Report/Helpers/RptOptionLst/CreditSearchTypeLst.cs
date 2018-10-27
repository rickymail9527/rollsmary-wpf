using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst
{

    public class CreditSearchTypeLst : OptionLstBase {

        public CreditSearchTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "IncreaseAmt", Title = Lang.txtAddAmt });
                Options.Add(new Option() { Key = "DecreaseAmt", Title = Lang.txtDecreaseAmt });
                Options.Add(new Option() { Key = "StopM", Title = Lang.txtCreditTypeStopM });
                Options.Add(new Option() { Key = "CancelStopM", Title = Lang.txtCancelCreditTypeStopM });
            }
        }
    }
}