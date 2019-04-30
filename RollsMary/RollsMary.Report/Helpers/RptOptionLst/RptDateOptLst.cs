using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class RptDateOptLst : OptionLstBase {
        public RptDateOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = DateOptType.ID.ToString(), Title = Lang.txtInterDate });
                Options.Add(new Option() { Key = DateOptType.UD.ToString(), Title = Lang.txtOperateDate });
            }
        }
    }
}
