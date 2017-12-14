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
            __lst.Add(new Option() { Key = "ROLLING_MULTIPLE", Title = Lang.txttmpRollingMultiple });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_RETURNM", Title = Lang.txtTotalRollingReturnM });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_MARKER", Title = Lang.txtTotalRollingMarker });
            __lst.Add(new Option() { Key = "TOTAL_OVERSEA_ROLLING", Title = Lang.txtTotalOverSeaRolling });
            __lst.Add(new Option() { Key = "TOTAL_FOREIGN_TOUR_CNT", Title = Lang.txtTotalForeignTourCnt });
            __lst.Add(new Option() { Key = "CURRENT_MONTH_NEW_AGENT_CNT", Title = Lang.txtCurrentMonthNewAgentCnt });
            __lst.Add(new Option() { Key = "CURRENT_MONTH_NEW_AGENT_ROLLING", Title = Lang.txtCurrentMonthNewAgentRolling });
            __lst.Add(new Option() { Key = "CURRENT_MONTH_NEW_MARKER_AGENT_CNT", Title = Lang.txtCurrentMonthNewMarkerAgentCnt });
            __lst.Add(new Option() { Key = "RETENTION_RATIO", Title = Lang.txtRetentionRatio });
            __lst.Add(new Option() { Key = "BOOKING_AGENT_RATIO", Title = Lang.wBookingAgentRatio });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}