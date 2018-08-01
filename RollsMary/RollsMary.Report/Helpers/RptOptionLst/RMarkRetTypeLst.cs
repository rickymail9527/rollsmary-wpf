using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class RMarkRetTypeLst : OptionLstBase {
        public RMarkRetTypeLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "R", Title = Lang.txtSMRM });
                Options.Add(new Option() { Key = "M", Title = Lang.txtMRM });
                Options.Add(new Option() { Key = "C", Title = Lang.txtCRM });
                Options.Add(new Option() { Key = "W", Title = Lang.txtGRM });
                Options.Add(new Option() { Key = "S", Title = Lang.txtCommRetM });
            }
        }
    }
}