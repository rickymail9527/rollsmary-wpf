using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class SpMarkerTranSearchTypeLst : OptionLstBase {
        public SpMarkerTranSearchTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "S", Title = Lang.txtSO });
                Options.Add(new Option() { Key = "I", Title = Lang.txtTranGroupI });
                Options.Add(new Option() { Key = "CI", Title = Lang.txtComIOU });
                Options.Add(new Option() { Key = "TS", Title = Lang.txtInsSave });
            }
        }
    }
}
