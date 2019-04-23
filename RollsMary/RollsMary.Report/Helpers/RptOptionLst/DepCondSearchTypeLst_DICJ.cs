using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class DepCondSearchTypeLst_DICJ : OptionLstBase {
        public DepCondSearchTypeLst_DICJ() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = DepCondSearchType.I.ToString(), Title = Lang.global_txtChipTranTypeI });
                Options.Add(new Option() { Key = DepCondSearchType.B.ToString(), Title = Lang.txtChipTranTypeB });
                Options.Add(new Option() { Key = DepCondSearchType.F.ToString(), Title = Lang.txtFMSCard });
            }
        }
    }
}