using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class MarkerSearchTypeLst : OptionLstBase {
        public MarkerSearchTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "O", Title = Lang.global_optMarker_O });
                Options.Add(new Option() { Key = "C", Title = Lang.global_optMarker_C });
            }
        }
    }
}