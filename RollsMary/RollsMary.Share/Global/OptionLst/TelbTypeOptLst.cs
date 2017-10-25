using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();

        static TelbTypeOptLst() {
            __lst.Add(new Option() { Key = "BUYCHIPONCE", Title = Lang.txtOneTimeBuyChip });
            __lst.Add(new Option() { Key = "BUYCHIP", Title = Lang.txtBuyChip });
            __lst.Add(new Option() { Key = "PLAYEXIT", Title = Lang.txtOutSite });
            __lst.Add(new Option() { Key = "CHECKIN", Title = Lang.txtCheckIn });
            __lst.Add(new Option() { Key = "ADDCAPITAL", Title = Lang.txtAddCapital });

            __lstV2.Add(new Option() { Key = "FUND_IN", Title = Lang.txtFundIn });
            __lstV2.Add(new Option() { Key = "PLAYEXIT", Title = Lang.txtOutSite });
            __lstV2.Add(new Option() { Key = "EXCHANGE", Title = Lang.action_EXCHANGE_type });
            __lstV2.Add(new Option() { Key = "ROLLBACK", Title = Lang.txtCancelExchange });
            __lstV2.Add(new Option() { Key = "ROLLING", Title = Lang.txtRollingExchange });
            __lstV2.Add(new Option() { Key = "ROLLING", Title = Lang.txtRollingExchange });
            __lstV2.Add(new Option() { Key = "ROLLING", Title = Lang.txtRollingExchange });
            __lstV2.Add(new Option() { Key = "FUND_OUT", Title = Lang.txtFundOut });
            __lstV2.Add(new Option() { Key = "FUND_OUT_PROCESS", Title = Lang.txtFundOutProcess });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_V2 { get { return __lstV2; } }
    }
}