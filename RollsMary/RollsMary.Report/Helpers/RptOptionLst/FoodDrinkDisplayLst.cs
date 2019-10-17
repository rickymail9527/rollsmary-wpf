using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class FoodDrinkDisplayLst : OptionLstBase {
        public FoodDrinkDisplayLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = RFOODDRINKBFType.DF.ToString(), Title = Lang.txtFReRecord });
                Options.Add(new Option() { Key = RFOODDRINKBFType.DFRTN.ToString(), Title = Lang.txtAccURecord });
                Options.Add(new Option() { Key = RFOODDRINKBFType.CURRENT.ToString(), Title = Lang.txtTMthRecord });
            }
        }
    }
}
