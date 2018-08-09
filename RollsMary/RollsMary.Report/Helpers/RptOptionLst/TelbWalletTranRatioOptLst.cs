using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class TelbWalletTranRatioOptLst : OptionLstBase {

        public TelbWalletTranRatioOptLst() {
            if (Options == null) {
                List<Option> _lst = new List<Option>();
                _lst.Add(new Option() { Key = "-1", Title = Lang.txtAll });
                _lst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
                _lst.Add(new Option() { Key = "50.0000", Title = "50%" });
                _lst.Add(new Option() { Key = "86.0000", Title = "86%" });
                _lst.Add(new Option() { Key = "88.0000", Title = "88%" });
                Options = _lst;

            }




        }
    }
}
