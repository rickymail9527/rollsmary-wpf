using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RoleTargetTypeLst {

        private static List<OptionList> __lst = new List<OptionList>();

        private static List<Option> __lst_Develop = new List<Option>();
        private static List<Option> __lst_ReturnM = new List<Option>();

        static RoleTargetTypeLst() {

            #region KPI 項目分佈
            __lst.Add(new OptionList() { Title = Lang.txtRTBOOKING_AGENT_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "BOOKING_AGENT_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTCASH_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "CASH_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTCNY_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "CNY_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTCREDIT_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "CREDIT_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTFOREIGN_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "FOREIGN_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTGROUP_TTL_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "GROUP_TTL_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTMARKER_RTN_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "MARKER_RTN_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTOPERATE_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "OPERATE_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTOVERSEA_ROLLING_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "OVERSEA_ROLLING_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTRETENTION_RATIO + Lang.global_txtPercentageSign, Type = MDRoleTargetCategory.KPI_ITEM_RATIO.ToString(), Key = "RETENTION_RATIO", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 目標
            __lst.Add(new OptionList() { Title = Lang.txtRTCASH_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "CASH_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTCNY_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "CNY_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTCREDIT_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "CREDIT_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTBOOKING_AGENT_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "BOOKING_AGENT_RATIO_TARGET", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTFOREIGN_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "FOREIGN_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTGROUP_TTL_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "GROUP_TTL_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTMARKER_RTN_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "MARKER_RTN_RATIO_TARGET", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTOPERATE_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "OPERATE_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTOVERSEA_ROLLING_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "OVERSEA_ROLLING_RATIO_TARGET", wDescr = TeamTargetTypeUnit.TenK.ToString() });
            __lst.Add(new OptionList() { Title = Lang.txtRTRETENTION_RATIO + Lang.txtTarget, Type = MDRoleTargetCategory.KPI_TARGET.ToString(), Key = "RETENTION_RATIO_TARGET", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 有效預約率 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTBOOKING_AGENT_RATIO + "T1", Type = MDRoleTargetCategory.BOOKING_AGENT_RATIO.ToString(), Key = "KPI_BOOKING_AGENT_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTBOOKING_AGENT_RATIO + "T2", Type = MDRoleTargetCategory.BOOKING_AGENT_RATIO.ToString(), Key = "KPI_BOOKING_AGENT_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 現金轉碼 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCASH_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.CASH_ROLLING_RATIO.ToString(), Key = "KPI_CASH_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCASH_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.CASH_ROLLING_RATIO.ToString(), Key = "KPI_CASH_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCASH_ROLLING_RATIO + "T3", Type = MDRoleTargetCategory.CASH_ROLLING_RATIO.ToString(), Key = "KPI_CASH_ROLLING_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCASH_ROLLING_RATIO + "T4", Type = MDRoleTargetCategory.CASH_ROLLING_RATIO.ToString(), Key = "KPI_CASH_ROLLING_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCASH_ROLLING_RATIO + "T5", Type = MDRoleTargetCategory.CASH_ROLLING_RATIO.ToString(), Key = "KPI_CASH_ROLLING_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCASH_ROLLING_RATIO + "T6", Type = MDRoleTargetCategory.CASH_ROLLING_RATIO.ToString(), Key = "KPI_CASH_ROLLING_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 人民幣轉碼 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCNY_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.CNY_ROLLING_RATIO.ToString(), Key = "KPI_CNY_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCNY_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.CNY_ROLLING_RATIO.ToString(), Key = "KPI_CNY_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCNY_ROLLING_RATIO + "T3", Type = MDRoleTargetCategory.CNY_ROLLING_RATIO.ToString(), Key = "KPI_CNY_ROLLING_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCNY_ROLLING_RATIO + "T4", Type = MDRoleTargetCategory.CNY_ROLLING_RATIO.ToString(), Key = "KPI_CNY_ROLLING_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCNY_ROLLING_RATIO + "T5", Type = MDRoleTargetCategory.CNY_ROLLING_RATIO.ToString(), Key = "KPI_CNY_ROLLING_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCNY_ROLLING_RATIO + "T6", Type = MDRoleTargetCategory.CNY_ROLLING_RATIO.ToString(), Key = "KPI_CNY_ROLLING_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 轉碼倍數 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCREDIT_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.CREDIT_ROLLING_RATIO.ToString(), Key = "KPI_CREDIT_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTCREDIT_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.CREDIT_ROLLING_RATIO.ToString(), Key = "KPI_CREDIT_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 海外點轉碼 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTFOREIGN_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.FOREIGN_ROLLING_RATIO.ToString(), Key = "KPI_FOREIGN_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTFOREIGN_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.FOREIGN_ROLLING_RATIO.ToString(), Key = "KPI_FOREIGN_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTFOREIGN_ROLLING_RATIO + "T3", Type = MDRoleTargetCategory.FOREIGN_ROLLING_RATIO.ToString(), Key = "KPI_FOREIGN_ROLLING_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTFOREIGN_ROLLING_RATIO + "T4", Type = MDRoleTargetCategory.FOREIGN_ROLLING_RATIO.ToString(), Key = "KPI_FOREIGN_ROLLING_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTFOREIGN_ROLLING_RATIO + "T5", Type = MDRoleTargetCategory.FOREIGN_ROLLING_RATIO.ToString(), Key = "KPI_FOREIGN_ROLLING_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTFOREIGN_ROLLING_RATIO + "T6", Type = MDRoleTargetCategory.FOREIGN_ROLLING_RATIO.ToString(), Key = "KPI_FOREIGN_ROLLING_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 集團總轉碼 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTGROUP_TTL_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.GROUP_TTL_ROLLING_RATIO.ToString(), Key = "KPI_GROUP_TTL_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTGROUP_TTL_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.GROUP_TTL_ROLLING_RATIO.ToString(), Key = "KPI_GROUP_TTL_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTGROUP_TTL_ROLLING_RATIO + "T3", Type = MDRoleTargetCategory.GROUP_TTL_ROLLING_RATIO.ToString(), Key = "KPI_GROUP_TTL_ROLLING_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTGROUP_TTL_ROLLING_RATIO + "T4", Type = MDRoleTargetCategory.GROUP_TTL_ROLLING_RATIO.ToString(), Key = "KPI_GROUP_TTL_ROLLING_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTGROUP_TTL_ROLLING_RATIO + "T5", Type = MDRoleTargetCategory.GROUP_TTL_ROLLING_RATIO.ToString(), Key = "KPI_GROUP_TTL_ROLLING_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTGROUP_TTL_ROLLING_RATIO + "T6", Type = MDRoleTargetCategory.GROUP_TTL_ROLLING_RATIO.ToString(), Key = "KPI_GROUP_TTL_ROLLING_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 收帳率 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T1", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T2", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T3", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T4", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T5", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T6", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTMARKER_RTN_RATIO + "T7", Type = MDRoleTargetCategory.MARKER_RTN_RATIO.ToString(), Key = "KPI_MARKER_RTN_RATIO_T7", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 營運轉碼 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOPERATE_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.OPERATE_ROLLING_RATIO.ToString(), Key = "KPI_OPERATE_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOPERATE_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.OPERATE_ROLLING_RATIO.ToString(), Key = "KPI_OPERATE_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOPERATE_ROLLING_RATIO + "T3", Type = MDRoleTargetCategory.OPERATE_ROLLING_RATIO.ToString(), Key = "KPI_OPERATE_ROLLING_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOPERATE_ROLLING_RATIO + "T4", Type = MDRoleTargetCategory.OPERATE_ROLLING_RATIO.ToString(), Key = "KPI_OPERATE_ROLLING_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOPERATE_ROLLING_RATIO + "T5", Type = MDRoleTargetCategory.OPERATE_ROLLING_RATIO.ToString(), Key = "KPI_OPERATE_ROLLING_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOPERATE_ROLLING_RATIO + "T6", Type = MDRoleTargetCategory.OPERATE_ROLLING_RATIO.ToString(), Key = "KPI_OPERATE_ROLLING_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 海外廳轉碼 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOVERSEA_ROLLING_RATIO + "T1", Type = MDRoleTargetCategory.OVERSEA_ROLLING_RATIO.ToString(), Key = "KPI_OVERSEA_ROLLING_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOVERSEA_ROLLING_RATIO + "T2", Type = MDRoleTargetCategory.OVERSEA_ROLLING_RATIO.ToString(), Key = "KPI_OVERSEA_ROLLING_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOVERSEA_ROLLING_RATIO + "T3", Type = MDRoleTargetCategory.OVERSEA_ROLLING_RATIO.ToString(), Key = "KPI_OVERSEA_ROLLING_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOVERSEA_ROLLING_RATIO + "T4", Type = MDRoleTargetCategory.OVERSEA_ROLLING_RATIO.ToString(), Key = "KPI_OVERSEA_ROLLING_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOVERSEA_ROLLING_RATIO + "T5", Type = MDRoleTargetCategory.OVERSEA_ROLLING_RATIO.ToString(), Key = "KPI_OVERSEA_ROLLING_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTOVERSEA_ROLLING_RATIO + "T6", Type = MDRoleTargetCategory.OVERSEA_ROLLING_RATIO.ToString(), Key = "KPI_OVERSEA_ROLLING_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region KPI 回頭率 T
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTRETENTION_RATIO + "T1", Type = MDRoleTargetCategory.RETENTION_RATIO.ToString(), Key = "KPI_RETENTION_RATIO_T1", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTRETENTION_RATIO + "T2", Type = MDRoleTargetCategory.RETENTION_RATIO.ToString(), Key = "KPI_RETENTION_RATIO_T2", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTRETENTION_RATIO + "T3", Type = MDRoleTargetCategory.RETENTION_RATIO.ToString(), Key = "KPI_RETENTION_RATIO_T3", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTRETENTION_RATIO + "T4", Type = MDRoleTargetCategory.RETENTION_RATIO.ToString(), Key = "KPI_RETENTION_RATIO_T4", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTRETENTION_RATIO + "T5", Type = MDRoleTargetCategory.RETENTION_RATIO.ToString(), Key = "KPI_RETENTION_RATIO_T5", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            __lst.Add(new OptionList() { Title = "KPI" + Lang.txtRTRETENTION_RATIO + "T6", Type = MDRoleTargetCategory.RETENTION_RATIO.ToString(), Key = "KPI_RETENTION_RATIO_T6", wDescr = TeamTargetTypeUnit.Ratio.ToString() });
            #endregion

            #region 戶口流失率

            __lst.Add(new OptionList() { Key = "KPI_AGENTLOSS_RATIO_T1", Title = "KPI" + Lang.txtAgentLossRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.AGENTLOSS_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_AGENTLOSS_RATIO_T2", Title = "KPI" + Lang.txtAgentLossRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.AGENTLOSS_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_AGENTLOSS_RATIO_T3", Title = "KPI" + Lang.txtAgentLossRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.AGENTLOSS_RATIO.ToString() });

            #endregion

            #region 約見/飯局 /不達標 完成度

            __lst.Add(new OptionList() { Key = "KPI_DINMEETINCOMP_RATIO_T1", Title = "KPI" + Lang.txtDinnerMeetingInCompleteRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.DINMEETINCOMP_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_DINMEETINCOMP_RATIO_T2", Title = "KPI" + Lang.txtDinnerMeetingInCompleteRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.DINMEETINCOMP_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_DINMEETINCOMP_RATIO_T3", Title = "KPI" + Lang.txtDinnerMeetingInCompleteRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.DINMEETINCOMP_RATIO.ToString() });

            #endregion

            #region 戶口批額使用率

            __lst.Add(new OptionList() { Key = "KPI_CREDITUSAGE_RATIO_T1", Title = "KPI" + Lang.txtCreditUsageRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.CREDITUSAGE_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_CREDITUSAGE_RATIO_T2", Title = "KPI" + Lang.txtCreditUsageRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.CREDITUSAGE_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_CREDITUSAGE_RATIO_T3", Title = "KPI" + Lang.txtCreditUsageRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.CREDITUSAGE_RATIO.ToString() });

            #endregion

            #region 戶口自助訂務比例

            __lst.Add(new OptionList() { Key = "KPI_NONFOLLOWBKING_RATIO_T1", Title = "KPI" + Lang.txtNonFollowBookingRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.NONFOLLOWBKING_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_NONFOLLOWBKING_RATIO_T2", Title = "KPI" + Lang.txtNonFollowBookingRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.NONFOLLOWBKING_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_NONFOLLOWBKING_RATIO_T3", Title = "KPI" + Lang.txtNonFollowBookingRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.NONFOLLOWBKING_RATIO.ToString() });

            #endregion

            #region 開工戶口資料完成度

            __lst.Add(new OptionList() { Key = "KPI_ACTAGINFOCOMP_RATIO_T1", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.ACTAGINFOCOMP_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_ACTAGINFOCOMP_RATIO_T2", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.ACTAGINFOCOMP_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_ACTAGINFOCOMP_RATIO_T3", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.ACTAGINFOCOMP_RATIO.ToString() });

            #endregion

            __lst.Add(new OptionList() { Key = "KPI_ACTAGINFOCOMP_RATIO_T1", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T1", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.ACTAGINFOCOMP_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_ACTAGINFOCOMP_RATIO_T2", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T2", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.ACTAGINFOCOMP_RATIO.ToString() });
            __lst.Add(new OptionList() { Key = "KPI_ACTAGINFOCOMP_RATIO_T3", Title = "KPI" + Lang.txtActiveAgentInfoCompleteRatio + "T3", wDescr = TeamTargetTypeUnit.Ratio.ToString(), Type = MDRoleTargetCategory.ACTAGINFOCOMP_RATIO.ToString() });


            __lst_ReturnM.Add(new OptionList() { Key = "KPI_RETURNM_T1", Title = "KPI" + Lang.txtKPIReturnMRatio + "T1" });
            __lst_ReturnM.Add(new OptionList() { Key = "KPI_RETURNM_T2", Title = "KPI" + Lang.txtKPIReturnMRatio + "T2" });
            __lst_ReturnM.Add(new OptionList() { Key = "KPI_RETURNM_T3", Title = "KPI" + Lang.txtKPIReturnMRatio + "T3" });
            __lst_ReturnM.Add(new OptionList() { Key = "KPI_RETURNM_T4", Title = "KPI" + Lang.txtKPIReturnMRatio + "T4" });
            __lst_ReturnM.Add(new OptionList() { Key = "KPI_RETURNM_T5", Title = "KPI" + Lang.txtKPIReturnMRatio + "T5" });

            __lst_Develop.Add(new OptionList() { Key = "KPI_DEVELOP_T1", Title = "KPI" + Lang.txtDevelopRatio + "T1" });
            __lst_Develop.Add(new OptionList() { Key = "KPI_DEVELOP_T2", Title = "KPI" + Lang.txtDevelopRatio + "T2" });
            __lst_Develop.Add(new OptionList() { Key = "KPI_DEVELOP_T3", Title = "KPI" + Lang.txtDevelopRatio + "T3" });
            __lst_Develop.Add(new OptionList() { Key = "KPI_DEVELOP_T4", Title = "KPI" + Lang.txtDevelopRatio + "T4" });
            __lst_Develop.Add(new OptionList() { Key = "KPI_DEVELOP_T5", Title = "KPI" + Lang.txtDevelopRatio + "T5" });

        }

        public static List<OptionList> AllOptions { get { return __lst; } }
        public static List<OptionList> ItemRatioOptions { get { return __lst.FindAll(s => s.Type == "KPI_ITEM_RATIO"); } }
        public static List<OptionList> TargetOptions { get { return __lst.FindAll(s => s.Type == "KPI_TARGET"); } }
        public static List<OptionList> BookingAgentOptions { get { return __lst.FindAll(s => s.Type == "BOOKING_AGENT_RATIO"); } }
        public static List<OptionList> CashRollingOptions { get { return __lst.FindAll(s => s.Type == "CASH_ROLLING_RATIO"); } }
        public static List<OptionList> CNYRollingOptions { get { return __lst.FindAll(s => s.Type == "CNY_ROLLING_RATIO"); } }
        public static List<OptionList> CreditRollingRatioOptions { get { return __lst.FindAll(s => s.Type == "CREDIT_ROLLING_RATIO"); } }
        public static List<OptionList> ForeignRollingOptions { get { return __lst.FindAll(s => s.Type == "FOREIGN_ROLLING_RATIO"); } }
        public static List<OptionList> GroupRollingOptions { get { return __lst.FindAll(s => s.Type == "GROUP_TTL_ROLLING_RATIO"); } }
        public static List<OptionList> MarkerRtnOptions { get { return __lst.FindAll(s => s.Type == "MARKER_RTN_RATIO"); } }
        public static List<OptionList> OperateRollingOptions { get { return __lst.FindAll(s => s.Type == "OPERATE_ROLLING_RATIO"); } }
        public static List<OptionList> OverseaRollingOptions { get { return __lst.FindAll(s => s.Type == "OVERSEA_ROLLING_RATIO"); } }
        public static List<OptionList> RetentionOptions { get { return __lst.FindAll(s => s.Type == "RETENTION_RATIO"); } }

        public static List<Option> DevelopOptions { get { return __lst_Develop; } }
        public static List<Option> ReturnMOptions { get { return __lst_ReturnM; } }


    }
}