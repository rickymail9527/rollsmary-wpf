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
                // --2018 - 08 - 02 好E投 代理佣金(18年8月1日起) CNY 從88--> 85,   HKD 從86--> 80,
                _lst.Add(new Option() { Key = "80.0000", Title = "80%" });
                _lst.Add(new Option() { Key = "85.0000", Title = "85%" });
                _lst.Add(new Option() { Key = "86.0000", Title = "86%" });
                _lst.Add(new Option() { Key = "88.0000", Title = "88%" });
                Options = _lst;

            }




        }
    }
}
