using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstV2 = new List<Option>();
        private static List<Option> __lstV3 = new List<Option>();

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
            __lstV2.Add(new Option() { Key = "FUND_OUT", Title = Lang.txtFundOut });
            __lstV2.Add(new Option() { Key = "FUND_OUT_PROCESS", Title = Lang.txtFundOutProcess });

            __lstV3.Add(new Option() { Key = "FUND_IN", Title = Lang.txtTelbActionType_FUND_IN });
            __lstV3.Add(new Option() { Key = "FUND_IN_REQUEST", Title = Lang.txtTelbActionType_FUND_IN_REQUEST });
            __lstV3.Add(new Option() { Key = "FUND_OUT_REQUEST", Title = Lang.txtTelbActionType_FUND_OUT_REQUEST });
            __lstV3.Add(new Option() { Key = "FUND_OUT_SUCCESS", Title = Lang.txtTelbActionType_FUND_OUT_SUCCESS });
            __lstV3.Add(new Option() { Key = "PLAY_EXIT", Title = Lang.txtTelbActionType_PLAY_EXIT });
            __lstV3.Add(new Option() { Key = "TRANSFER_FUND_IN", Title = Lang.txtTelbActionType_TRANSFER_FUND_IN });
            __lstV3.Add(new Option() { Key = "TRANSFER_FUND_OUT", Title = Lang.txtTelbActionType_TRANSFER_FUND_OUT });
            __lstV3.Add(new Option() { Key = "EXCHANGE", Title = Lang.txtTelbActionType_EXCHANGE });
            __lstV3.Add(new Option() { Key = "ROLLBACK_EXCHANGE", Title = Lang.txtTelbActionType_ROLLBACK_EXCHANGE });
            __lstV3.Add(new Option() { Key = "ROLLING", Title = Lang.txtTelbActionType_ROLLING });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> Options_V2 { get { return __lstV2; } }

        public static List<Option> Options_V3 { get { return __lstV3; } }
    }
}