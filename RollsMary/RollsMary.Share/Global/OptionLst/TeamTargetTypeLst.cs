using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TeamTargetTypeLst {

        private static List<Option> __lst = new List<Option>();

        static TeamTargetTypeLst() {
            __lst.Add(new Option() { Key = "CASH_ROLLING", Title = Lang.txtTeamTargetType_CashRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "IOU_ROLLING", Title = Lang.txtTeamTargetType_IOURolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "CNY_ROLLING", Title = Lang.txtTeamTargetType_CNYRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "OPERATE_ROLLING", Title = Lang.txtTeamTargetType_OperateRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "WIN_LOSS", Title = Lang.txtWinLoss, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "CREDIT_TOTAL_ROLLING", Title = Lang.txtCreditAccount + Lang.txtTotalRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "CASH_TOTAL_ROLLING", Title = Lang.txtCashAccount + Lang.txtTotalRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "ROLLING_MULTIPLE", Title = Lang.txttmpRollingMultiple, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_RETURNM", Title = Lang.txtTotalRollingReturnM, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_MARKER", Title = Lang.txtTotalRollingMarker, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_OVERSEA_ROLLING", Title = Lang.txtTotalOverSeaRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_FOREIGN_TOUR_CNT", Title = Lang.txtTotalForeignTourCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "NEW_AGENT_CNT", Title = Lang.txtCurrentMonthNewAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "NEW_AGENT_ROLLING", Title = Lang.txtCurrentMonthNewAgentRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "NEW_MARKER_AGENT_CNT", Title = Lang.txtCurrentMonthNewMarkerAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "RETENTION_RATIO", Title = Lang.txtRetentionRatio, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "BOOKING_AGENT_RATIO", Title = Lang.wBookingAgentRatio, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_AGENT_CNT", Title = Lang.txtGroupTotalRollingAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_MARKER_AGENT_CNT", Title = Lang.txtTotalMarkerAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "OPERATE_AGENT_CNT", Title = Lang.txtTeamTargetType_OperateAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "CNY_AGENT_CNT", Title = Lang.txtTeamTargetType_CNYAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AANDB_AGENT_CNT", Title = Lang.txtTeamTargetType_AandBAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_TEL_AGENT_CNT", Title = Lang.txtTotalRollingTelAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_TELEBET_AGENT_CNT", Title = Lang.txtTotalRollingTelebetAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING", Title = Lang.txtTeamTargetType_TotalRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_TEL", Title = Lang.txtTotalRollingTel, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING_TELEBET", Title = Lang.txtTotalRollingTelebet, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "AREA_MACAU", Title = Lang.txtTeamTargetType_Macau, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_PHILIPPINES", Title = Lang.txtTeamTargetType_Philippines, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_KOREA", Title = Lang.txtTeamTargetType_Korea, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_VIETNAM", Title = Lang.txtTeamTargetType_Vietnam, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_AUSTRALIA", Title = Lang.txtTeamTargetType_Australia, wDescr = TeamTargetTypeUnit.Person.ToString() });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}