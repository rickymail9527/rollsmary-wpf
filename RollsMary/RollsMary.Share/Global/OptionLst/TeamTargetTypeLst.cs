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
            //__lst.Add(new Option() { Key = "TOTAL_ROLLING_TEL_AGENT_CNT", Title = Lang.txtTotalRollingTelAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            //__lst.Add(new Option() { Key = "TOTAL_TELEBET_AGENT_CNT", Title = Lang.txtTotalRollingTelebetAgentCnt, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "TOTAL_ROLLING", Title = Lang.txtTeamTargetType_TotalRolling, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            //__lst.Add(new Option() { Key = "TOTAL_ROLLING_TEL", Title = Lang.txtTotalRollingTel, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            //__lst.Add(new Option() { Key = "TOTAL_ROLLING_TELEBET", Title = Lang.txtTotalRollingTelebet, wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new Option() { Key = "AREA_MACAU", Title = Lang.txtTeamTargetType_Macau, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_PHILIPPINES", Title = Lang.txtTeamTargetType_Philippines, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_KOREA", Title = Lang.txtTeamTargetType_Korea, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_VIETNAM", Title = Lang.txtTeamTargetType_Vietnam, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "AREA_AUSTRALIA", Title = Lang.txtTeamTargetType_Australia, wDescr = TeamTargetTypeUnit.Person.ToString() });

            #region KPI V2

            #region 地區
            __lst.Add(new Option() { Key = "KPI_AREA_T1", Title = Lang.txtTeamTargetType_KPI_Area + "T1", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_T2", Title = Lang.txtTeamTargetType_KPI_Area + "T2", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_T3", Title = Lang.txtTeamTargetType_KPI_Area + "T3", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_T4", Title = Lang.txtTeamTargetType_KPI_Area + "T4", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_T5", Title = Lang.txtTeamTargetType_KPI_Area + "T5", wDescr = TeamTargetTypeUnit.Person.ToString() });

            __lst.Add(new Option() { Key = "KPI_AREA_MACAU", Title = Lang.txtTeamTargetType_KPI_Area_Macau, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_PHILIPPINES", Title = Lang.txtTeamTargetType_KPI_Area_Philippines, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_KOREA", Title = Lang.txtTeamTargetType_KPI_Area_Korea, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_VIETNAM", Title = Lang.txtTeamTargetType_KPI_Area_Vietnam, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_AUSTRALIA", Title = Lang.txtTeamTargetType_KPI_Area_Australia, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_CAMBODIA", Title = Lang.txtTeamTargetType_KPI_Area_Cambodia, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_FOREIGNTOUR", Title = Lang.txtTeamTargetType_KPI_Area_ForeignTour, wDescr = TeamTargetTypeUnit.Person.ToString() });
            #endregion

            #region 產品
            __lst.Add(new Option() { Key = "KPI_PRODUCT_CNY_T1", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.txtCNY, "T1"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_CNY_T2", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.txtCNY, "T2"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_CNY_T3", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.txtCNY, "T3"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_CNY_T4", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.txtCNY, "T4"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_CNY_T5", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.txtCNY, "T5"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            __lst.Add(new Option() { Key = "KPI_PRODUCT_OPERATE_T1", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtOperate, "T1"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_OPERATE_T2", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtOperate, "T2"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_OPERATE_T3", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtOperate, "T3"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_OPERATE_T4", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtOperate, "T4"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_OPERATE_T5", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtOperate, "T5"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            __lst.Add(new Option() { Key = "KPI_PRODUCT_TELB_T1", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtTelB, "T1"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_TELB_T2", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtTelB, "T2"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_TELB_T3", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtTelB, "T3"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_TELB_T4", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtTelB, "T4"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_TELB_T5", Title = string.Format("{0} - {1} - {2}", Lang.txtTeamTargetType_KPI_Product, Lang.global_txtTelB, "T5"), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region 比例
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T1", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T2", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T3", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T4", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T5", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region 入場天數
            __lst.Add(new Option() { Key = "KPI_AVG_AGENT_INPLACE", Title = Lang.txtTeamTargetType_KPI_Avg_Agent_InPlace, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_DAY_TREND_TARGET", Title = Lang.txtTeamTargetType_KPI_DAY_TREND_TARGET, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T1", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T2", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T3", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T4", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T5", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region 預約
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO_T1", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO_T2", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO_T3", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO_T4", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO_T5", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region 玩家組 & 代理組 +/- 分項目

            //收帳率
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T1", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T2", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T3", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T4", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T5", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T6", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_T7", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + "T7", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            __lst.Add(new Option() { Key = "KPI_MARKER_RTN_RATIO_PERIOD_TARGET", Title = Lang.txtTeamTargetType_KPI_Marker_Rtn_Ratio + Lang.global_txtYearMth + Lang.txtTarget, wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            //新批額
            __lst.Add(new Option() { Key = "KPI_NEW_MARKER_AGENT", Title = Lang.txtTeamTargetType_KPI_New_Marker_Agent, wDescr = TeamTargetTypeUnit.Person.ToString() });

            //轉碼倍數
            __lst.Add(new Option() { Key = "KPI_ROLLING_RATIO", Title = Lang.txtTeamTargetType_KPI_Rolling_Ratio, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 項目分佈

            __lst.Add(new Option() { Key = "KPI_ITEM_AREA_RATIO_PLAYER", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_Area_Ratio, Lang.txtTeamTargetType_Player_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_PRODUCT_RATIO_PLAYER", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_Product_Ratio, Lang.txtTeamTargetType_Player_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_INPLACE_RATIO_PLAYER", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_InPlace_Ratio, Lang.txtTeamTargetType_Player_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_ONDUTY_RATIO_PLAYER", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_OnDuty_Ratio, Lang.txtTeamTargetType_Player_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_BOOKING_RATIO_PLAYER", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_Booking_Ratio, Lang.txtTeamTargetType_Player_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            __lst.Add(new Option() { Key = "KPI_ITEM_AREA_RATIO_AGENT", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_Area_Ratio, Lang.txtTeamTargetType_Agent_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_PRODUCT_RATIO_AGENT", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_Product_Ratio, Lang.txtTeamTargetType_Agent_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_INPLACE_RATIO_AGENT", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_InPlace_Ratio, Lang.txtTeamTargetType_Agent_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ITEM_ONDUTY_RATIO_AGENT", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Item_OnDuty_Ratio, Lang.txtTeamTargetType_Agent_Team), wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            #endregion

            #region 得分層級


            __lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T1", Title = Lang.txtTeamTargetType_Below_Avg, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T2", Title = Lang.txtTeamTargetType_Avg, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T3", Title = Lang.txtTeamTargetType_Above_Avg, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T4", Title = Lang.txtTeamTargetType_Perfect, wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T5", Title = Lang.txtTeamTargetType_Max, wDescr = TeamTargetTypeUnit.Person.ToString() });

            //__lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T1", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Point_Level, Lang.txtTeamTargetType_Below_Avg), wDescr = TeamTargetTypeUnit.Person.ToString() });
            //__lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T2", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Point_Level, Lang.txtTeamTargetType_Avg), wDescr = TeamTargetTypeUnit.Person.ToString() });
            //__lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T3", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Point_Level, Lang.txtTeamTargetType_Above_Avg), wDescr = TeamTargetTypeUnit.Person.ToString() });
            //__lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T4", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Point_Level, Lang.txtTeamTargetType_Perfect), wDescr = TeamTargetTypeUnit.Person.ToString() });
            //__lst.Add(new Option() { Key = "KPI_POINT_LEVEL_T5", Title = string.Format("{0} - {1}", Lang.txtTeamTargetType_KPI_Point_Level, Lang.txtTeamTargetType_Max), wDescr = TeamTargetTypeUnit.Person.ToString() });
            #endregion

            #region 戶口流失率

            __lst.Add(new Option() { Key = "KPI_AGENTLOSS_RATIO_T1", Title = "KPI" + Lang.txtAgentLossRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AGENTLOSS_RATIO_T2", Title = "KPI" + Lang.txtAgentLossRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AGENTLOSS_RATIO_T3", Title = "KPI" + Lang.txtAgentLossRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            #endregion

            #region 約見/飯局 /不達標 完成度

            __lst.Add(new Option() { Key = "KPI_DINMEETINCOMP_RATIO_T1", Title = "KPI" + Lang.txtDinnerMeetingInCompleteRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_DINMEETINCOMP_RATIO_T2", Title = "KPI" + Lang.txtDinnerMeetingInCompleteRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_DINMEETINCOMP_RATIO_T3", Title = "KPI" + Lang.txtDinnerMeetingInCompleteRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            #endregion

            #region 戶口批額使用率

            __lst.Add(new Option() { Key = "KPI_CREDITUSAGE_RATIO_T1", Title = "KPI" + Lang.txtCreditUsageRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_CREDITUSAGE_RATIO_T2", Title = "KPI" + Lang.txtCreditUsageRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_CREDITUSAGE_RATIO_T3", Title = "KPI" + Lang.txtCreditUsageRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            #endregion

            #region 戶口自助訂務比例

            __lst.Add(new Option() { Key = "KPI_NONFOLLOWBKING_RATIO_T1", Title = "KPI" + Lang.txtNonFollowBookingRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_NONFOLLOWBKING_RATIO_T2", Title = "KPI" + Lang.txtNonFollowBookingRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_NONFOLLOWBKING_RATIO_T3", Title = "KPI" + Lang.txtNonFollowBookingRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            #endregion

            #region 開工戶口資料完成度

            __lst.Add(new Option() { Key = "KPI_ACTAGINFOCOMP_RATIO_T1", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ACTAGINFOCOMP_RATIO_T2", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ACTAGINFOCOMP_RATIO_T3", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            #endregion

            #endregion

            #region KPI
            /*
            //澳門區
            __lst.Add(new Option() { Key = "KPI_AREA_MACAU_T1", Title = Lang.txtTeamTargetType_KPI_Area_Macau + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_MACAU_T2", Title = Lang.txtTeamTargetType_KPI_Area_Macau + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_MACAU_T3", Title = Lang.txtTeamTargetType_KPI_Area_Macau + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_MACAU_T4", Title = Lang.txtTeamTargetType_KPI_Area_Macau + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_MACAU_T5", Title = Lang.txtTeamTargetType_KPI_Area_Macau + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_MACAU_T6", Title = Lang.txtTeamTargetType_KPI_Area_Macau + "T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            //海外區
            __lst.Add(new Option() { Key = "KPI_AREA_PHILIPPINES", Title = Lang.txtTeamTargetType_KPI_Area_Philippines, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_KOREA", Title = Lang.txtTeamTargetType_KPI_Area_Korea, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_VIETNAM", Title = Lang.txtTeamTargetType_KPI_Area_Vietnam, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_AUSTRALIA", Title = Lang.txtTeamTargetType_KPI_Area_Australia, wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            __lst.Add(new Option() { Key = "KPI_AREA_FOREIGNAREA_T1", Title = Lang.txtTeamTargetType_KPI_Area_ForeignArea + "T1", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_FOREIGNAREA_T2", Title = Lang.txtTeamTargetType_KPI_Area_ForeignArea + "T2", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_FOREIGNAREA_T3", Title = Lang.txtTeamTargetType_KPI_Area_ForeignArea + "T3", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_AREA_FOREIGNAREA_T4", Title = Lang.txtTeamTargetType_KPI_Area_ForeignArea + "T4", wDescr = TeamTargetTypeUnit.Person.ToString() });

            //海外團
            __lst.Add(new Option() { Key = "KPI_AREA_FOREIGNTOUR", Title = Lang.txtTeamTargetType_KPI_Area_ForeignTour, wDescr = TeamTargetTypeUnit.Person.ToString() });

            //產品
            __lst.Add(new Option() { Key = "KPI_PRODUCT_T1", Title = Lang.txtTeamTargetType_KPI_Product + "T1", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_T2", Title = Lang.txtTeamTargetType_KPI_Product + "T2", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_T3", Title = Lang.txtTeamTargetType_KPI_Product + "T3", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_T4", Title = Lang.txtTeamTargetType_KPI_Product + "T4", wDescr = TeamTargetTypeUnit.Person.ToString() });
            __lst.Add(new Option() { Key = "KPI_PRODUCT_T5", Title = Lang.txtTeamTargetType_KPI_Product + "T5", wDescr = TeamTargetTypeUnit.Person.ToString() });

            //比例
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T1", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T2", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T3", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T4", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T5", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_ONDUTY_RATIO_T6", Title = Lang.txtTeamTargetType_KPI_OnDuty_Ratio + "T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            //場次
            __lst.Add(new Option() { Key = "KPI_AVG_AGENT_INPLACE", Title = Lang.txtTeamTargetType_KPI_Avg_Agent_InPlace, wDescr = TeamTargetTypeUnit.Person.ToString() });

            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T1", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T2", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T3", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T4", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T5", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_INPLACE_RATIO_T6", Title = Lang.txtTeamTargetType_KPI_InPlace_Ratio + "T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            //新批額
            __lst.Add(new Option() { Key = "KPI_NEW_MARKER_AGENT", Title = Lang.txtTeamTargetType_KPI_New_Marker_Agent, wDescr = TeamTargetTypeUnit.Person.ToString() });

            //預約比例
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO_FACTOR", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio_Factor, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new Option() { Key = "KPI_BOOKING_AGENT_RATIO", Title = Lang.txtTeamTargetType_KPI_Booking_Agent_Ratio, wDescr = TeamTargetTypeUnit.Ratio.ToString() });

            //轉碼倍數
            __lst.Add(new Option() { Key = "KPI_ROLLIG_RATIO", Title = Lang.txtTeamTargetType_KPI_Rolling_Ratio, wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            */
            #endregion
        }

        public static List<Option> Options { get { return __lst; } }
    }
}