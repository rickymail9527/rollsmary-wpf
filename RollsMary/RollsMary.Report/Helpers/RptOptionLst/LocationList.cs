using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Report.Helpers.RptOptionLst {
    public class LocationList : OptionLstBase {
        public LocationList() {
            if (Options == null) {
                Options = Share.Global.OptionLst.LocationGrpLst.OptionsAll;
            }
        }
    }
}
