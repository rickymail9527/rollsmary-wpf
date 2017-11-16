using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Report.Helpers.RptOptionLst {
    public class ShowUsrIdLst : OptionLstBase {

        public ShowUsrIdLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "Y", Title = Lang.txtShowUsrId });
                Options.Add(new Option() { Key = "N", Title = Lang.txtShowUsrCName });
            }
        }

    }
}
