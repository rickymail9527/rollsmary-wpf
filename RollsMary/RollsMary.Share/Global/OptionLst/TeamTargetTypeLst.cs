using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TeamTargetTypeLst {
        private static List<Option> __lst = new List<Option>();

        static TeamTargetTypeLst() {
            __lst.Add(new Option() { Key = "CASH_ROLLING", Title = Lang.txtTeamTargetType_CashRolling });
            __lst.Add(new Option() { Key = "IOU_ROLLING", Title = Lang.txtTeamTargetType_IOURolling });
            __lst.Add(new Option() { Key = "CNY_ROLLING", Title = Lang.txtTeamTargetType_CNYRolling });
            __lst.Add(new Option() { Key = "OPERATE_ROLLING", Title = Lang.txtTeamTargetType_OperateRolling });
			__lst.Add(new Option() { Key = "WIN_LOSS", Title = Lang.txtWinLoss });
			__lst.Add(new Option() { Key = "CREDIT_TOTAL_ROLLING", Title = Lang.txtCreditAccount + Lang.txtTotalRolling });
			__lst.Add(new Option() { Key = "CASH_TOTAL_ROLLING", Title = Lang.txtCashAccount + Lang.txtTotalRolling });
		}

        public static List<Option> Options { get { return __lst; } }
    }
}