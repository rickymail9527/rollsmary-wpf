using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class OperateInfoDetailOptLst : OptionLstBase {
        public OperateInfoDetailOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "0", Title = Lang.All });
                Options.Add(new Option() { Key = "1", Title = Lang.lblMainIntroduce });
                Options.Add(new Option() { Key = "2", Title = Lang.lblOthersIntroduce });
            }
        }
    }
}
