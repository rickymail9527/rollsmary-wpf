using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletActionTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TelbAgentWalletActionTypeLst() {
            _lst.Add(new Option() { Key = "CASH_IN", Title = Lang.TranType_CASH_IN });
            _lst.Add(new Option() { Key = "CASH_IN_ROLLBACK", Title = Lang.TranType_CASH_IN_ROLLBACK });
            _lst.Add(new Option() { Key = "TB_ASSIGN_POINT", Title = Lang.TranType_TB_ASSIGN_POINT });
            _lst.Add(new Option() { Key = "ASSIGN_POINT", Title = Lang.TranType_ASSIGN_POINT });
            _lst.Add(new Option() { Key = "PLAY_EXIT_SETTLE", Title = Lang.TranType_PLAY_EXIT_SETTLE });
            _lst.Add(new Option() { Key = "FUND_OUT_SETTLE", Title = Lang.TranType_FUND_OUT_SETTLE });
            _lst.Add(new Option() { Key = "CASH_OUT", Title = Lang.TranType_CASH_OUT });
            _lst.Add(new Option() { Key = "RESET_CASH_IN", Title = Lang.txtTelebetWalletReset });
            _lst.Add(new Option() { Key = "RESET_WALLET", Title = Lang.txtTelebetWalletReset });


        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}