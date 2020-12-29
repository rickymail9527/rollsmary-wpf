using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class TelbTranVerOptLst : RollsMary.Base.Helpers.OptionLstBase {
        public TelbTranVerOptLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "0", Title = Lang.txtAll });
                Options.Add(new Option() { Key = "1", Title = Lang.txtTelbTranVer_v1 });
                Options.Add(new Option() { Key = "2", Title = Lang.txtTelbTranVer_v2 });
            }
        }
    }
}
