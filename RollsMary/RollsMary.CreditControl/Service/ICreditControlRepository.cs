using RollsMary.CreditControl.CreditControlService;
using System.Threading.Tasks;

namespace RollsMary.CreditControl.Service {
    public interface ICreditControlRepository {
        Task<GetCreditControlAgentListRp> GetCreditControlAgentListAsync(GetCreditControlAgentListRt pGetCreditControlAgentListRt);
        Task<GetCreditControlAgentListV2Rp> GetCreditControlAgentListV2Async(GetCreditControlAgentListV2Rt pGetCreditControlAgentListV2Rt);
        Task<GetCreditControlAgentContactHistoryRp> GetCreditControlAgentContactHistoryAsync(GetCreditControlAgentContactHistoryRt pGetCreditControlAgentContactHistoryRt);
        Task<GetCreditControlAgentContactHistoryV2Rp> GetCreditControlAgentContactHistoryV2Async(GetCreditControlAgentContactHistoryV2Rt pGetCreditControlAgentContactHistoryV2Rt);
        GetCreditControlAgentContactHistoryV2Rp GetCreditControlAgentContactHistoryV2(GetCreditControlAgentContactHistoryV2Rt pGetCreditControlAgentContactHistoryV2Rt);
        Task<GetCreditControlAgentContactPersonRp> GetCreditControlAgentContactPersonAsync(GetCreditControlAgentContactPersonRt pGetCreditControlAgentContactPersonRt);
        Task<GetCreditControlAgentDocumentRp> GetCreditControlAgentDocumentAsync(GetCreditControlAgentDocumentRt pGetCreditControlAgentDocumentRt);
        Task<GetCreditControlAgentIOUOutstandingRp> GetCreditControlAgentIOUOutstandingAsync(GetCreditControlAgentIOUOutstandingRt pGetCreditControlAgentIOUOutstandingRt);
        Task<GetCreditControl_AgentCreditRp> GetCreditControl_AgentCreditAsync(GetCreditControl_AgentCreditRt pGetCreditControl_AgentCreditRt);
        Task<GetCreditControlAgentIOUReturnRp> GetCreditControlAgentIOUReturnAsync(GetCreditControlAgentIOUOutstandingRt pRt);
        GetCreditControlBookmarkRp GetCreditControlBookmark(GetCreditControlBookmarkRt pGetCreditControlBookmarkRt);
        Task<GetCreditControlAgentStoreRp> GetCreditControlAgentStoreAsync(GetCreditControlAgentIOUOutstandingRt pRt);
        Task<GetCreditControlAgent_PenaltyRp> GetCreditControlAgent_PenaltyAsync(GetCreditControlAgent_PenaltyRt pRt);
        GetCreditControl_FreezeRp GetCreditControl_Freeze(GetCreditControl_FreezeRt pRt);
        Task<GetCreditControl_FreezeRp> GetCreditControl_FreezeAsync(GetCreditControl_FreezeRt pRt);
        GetCreditControl_FreezeV2Rp GetCreditControl_FreezeV2(GetCreditControl_FreezeRt pRt);
        Task<GetCreditControl_FreezeV2Rp> GetCreditControl_FreezeV2Async(GetCreditControl_FreezeRt pRt);
        GetCreditControl_FreezeDtlRp GetCreditControl_FreezeDtl(GetCreditControl_FreezeDtlRt pRt);
        Task<GetCreditControl_FreezeDtlRp> GetCreditControl_FreezeDtlAsync(GetCreditControl_FreezeDtlRt pRt);
        Task<GetCreditControlAssessRp> GetCreditControlAssessAsync(GetCreditControlAssessRt pRt);
        Task<GetCreditControlAssessV2Rp> GetCreditControlAssessV2Async(GetCreditControlAssessV2Rt pRt);
        GetCreditControlAssessV2Rp GetCreditControlAssessV2(GetCreditControlAssessV2Rt pRt);
        Task<GetCreditControlAssess_ByRowIDRp> GetCreditControlAssess_ByRowIDAsync(GetByRowIdRt pRt);
        Task<GetCreditControl_ChipTran_DtlRp> GetCreditControl_ChipTran_DtlAsync(GetCreditControl_ChipTran_DtlRt pRt);
        Task<GetCreditControl_CapitalTran_DtlRp> GetCreditControl_CapitalTran_DtlAsync(GetCreditControl_CapitalTran_DtlRt pRt);
        GetCreditControl_BAmountByCurrCodeRp GetCreditControl_BAmountByCurrCode(GetCreditControl_BAmountByCurrCodeRt pRt);
        Task<GetCreditControl_AmountByCurrCodeRp> GetCreditControl_AmountByCurrCodeAsync(GetCreditControl_AmountByCurrCodeRt pRt);
        GetCreditControl_HoldChipAmtByCurrCodeRp GetCreditControl_HoldChipAmtByCurrCode(GetCreditControl_HoldChipAmtByCurrCodeRt pRt);
        GetChipTranRp GetChipTran(GetChipTranRt pRt);
        GetCreditControl_CommDtlRp GetCreditControl_CommDtl(GetCreditControl_CommDtlRt pRt);
        Task<GetCreditControlAgent_UpLvlRp> GetCreditControlAgent_UpLvlAsync(GetCreditControlAgent_UpLvlRt pRt);
        Task<GetCreditControlAgent_UpLvl_AgentLevelRp> GetCreditControlAgent_UpLvl_AgentLevelAsync(GetCreditControlAgent_UpLvl_AgentLevelRt pRt);
        Task<GetCreditControlAgent_UpLvl_DtlRp> GetCreditControlAgent_UpLvl_DtlAsync(GetCreditControlAgent_UpLvl_DtlRt pRt);
        GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt);
        Task<GetMonthlyInterestRp> GetMonthlyInterestAsync(GetMonthlyInterestRt pRt);
        Task<GetCreditControlAgentRollingRp> GetCreditControlAgentRollingAsync(GetCreditControlAgentRollingRt pRt);
        GetCreditControlMarkerDtlRp GetCreditControlMarkerDtl(GetCreditControlMarkerDtlRt pRt);
        Task<GetCreditControlMarkerSummaryRp> GetCreditControlMarkerSummaryAsync(GetCreditControlMarkerSummaryRt pRt);
        GetCreditControlMarkerSummaryDtlRp GetCreditControlMarkerSummaryDtl(GetCreditControlMarkerSummaryDtlRt pRt);
        Task<GetCreditControlMarkerReturnProportionChartRp> GetCreditControlMarkerReturnProportionChartAsync(GetCreditControlMarkerReturnProportionChartRt pRt);
        Task<GetCreditControlMarkerAnalysisRp> GetCreditControlMarkerAnalysisAsync(GetCreditControlMarkerAnalysisRt pRt);
        Task<GetCreditControlMarkerAnalysisChartRp> GetCreditControlMarkerAnalysisChartAsync(GetCreditControlMarkerAnalysisChartRt pRt);
        Task<GetCreditControlRollingChartRp> GetCreditControlRollingChartAsync(GetCreditControlRollingChartRt pRt);
        Task<GetCreditControlMarkerReturnExpireDtlProportionChartRp> GetCreditControlMarkerReturnExpireDtlProportionChartAsync(GetCreditControlMarkerReturnExpireDtlProportionChartRt pRt);
        Task<GetCreditControlMarkerReturnChartRp> GetCreditControlMarkerReturnChartAsync(GetCreditControlMarkerReturnChartRt pRt);
        Task<GetCreditControlCustWinLossTranListRp> GetCreditControlCustWinLossTranListAsync(GetCreditControlCustWinLossTranListRt pRt);
        Task<GetCreditControl_AllIOUTraceRp> GetCreditControl_AllIOUTraceAsync(GetCreditControl_AllIOUTraceRt pRt);
        Task<GetCreditControlNotice_ByAgentCodeInRp> GetCreditControlNotice_ByAgentCodeInAsync(GetCreditControlNotice_ByAgentCodeInRt pRt);
        Task<GetCreditControlPenaltyProblem_ByAgentCodeInRp> GetCreditControlPenaltyProblem_ByAgentCodeInAsync(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt);
        GetCreditControlNotice_ByAgentCodeInRp GetCreditControlNotice_ByAgentCodeIn(GetCreditControlNotice_ByAgentCodeInRt pRt);
        GetCreditControlPenaltyProblem_ByAgentCodeInRp GetCreditControlPenaltyProblem_ByAgentCodeIn(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt);
        Task<GetCreditControlTmpCredit_ByAgentCodeInRp> GetCreditControlTmpCredit_ByAgentCodeInAsync(GetCreditControlTmpCredit_ByAgentCodeInRt pRt);
        Task<GetCreditControlNotice_ByRowIDRp> GetCreditControlNotice_ByRowIDAsync(GetByRowIdRt pRt);
        Task<GetCreditControlPenaltyProblem_ByRowIDRp> GetCreditControlPenaltyProblem_ByRowIDAsync(GetByRowIdRt pRt);
        Task<GetCreditControlTmpCredit_ByRowIDRp> GetCreditControlTmpCredit_ByRowIDAsync(GetByRowIdRt pRt);
        Task<GetCreditControlNoticeDataRp> GetCreditControlNoticeDataAsync(GetCreditControlNoticeDataRt pRt);
        Task<GetCreditControlLabelDisplay_ByAgentCodeInRp> GetCreditControlLabelDisplay_ByAgentCodeInAsync(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt);
        GetCurrListByDateRp GetCurrListByDate();
        GetCreditControlMarkerSumRp GetCreditControlMarkerSum();
        Task<GetCreditControlAppointmentAnalysisRp> GetCreditControlAppointmentAnalysisAsync(GetCreditControlAppointmentAnalysisRt pRt);
        Task<GetCreditControlAppointmentAnalysisListRp> GetCreditControlAppointmentAnalysisListAsync(GetCreditControlAppointmentAnalysisListRt pRt);
        Task<GetCreditControlContactChartRp> GetCreditControlContactChartAsync(GetCreditControlContactChartRt pRt);
        Task<GetCreditControlContactNoContactLstRp> GetCreditControlContactNoContactLstAsync(GetCreditControlContactNoContactLstRt pRt);
        GetCreditControl_MthInterestByCompRp GetCreditControl_MthInterestByComp(GetCreditControl_MthInterestByCompRt pRt);
        GetCreditControl_AgentSummaryRp GetCreditControl_AgentSummary(GetCreditControl_AgentSummaryRt pRt);
        GetCreditControlCapitalRp GetCreditControlCapital(GetCreditControlCapitalRt pRt);
        GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt);
        Task<GetCreditControlMaxCreditMarkerRp> GetCreditControlMaxCreditMarkerAsync(GetCreditControlMaxCreditMarkerRt pRt);
        Task<GetCreditControlOverCreditMarkerRp> GetCreditControlOverCreditMarkerAsync(GetCreditControlOverCreditMarkerRt pRt);
        Task<GetAgentCredit_AgentCodeInRp> GetAgentCredit_AgentCodeIn(GetAgentCredit_AgentCodeInRt pRt);

        //Set
        Task<GetCreditControlContact_ByRowIDRp> GetCreditControlContact_ByRowIDAsync(GetByRowIdRt pRowID);
        Task<GetCreditControlContact_ByAgentCodeInRp> GetCreditControlContact_ByAgentCodeInAsync(GetCreditControlContact_ByAgentCodeInRt pRt);
        Task<SetCreditControlContactRp> SetCreditControlContactAsync(SetCreditControlContactRt pSetCreditControlContactRt);
        Task<SetCreditControlBookmarkRp> SetCreditControlBookmarkAsync(SetCreditControlBookmarkRt pSetCreditControlBookmarkRt);
        SetCreditControlAssessRp SetCreditControlAssess(SetCreditControlAssessRt pLst);
        SetCreditControlNoticeRp SetCreditControlNotice(SetCreditControlNoticeRt pLst);
        SetCreditControlPenaltyProblemRp SetCreditControlPenaltyProblem(SetCreditControlPenaltyProblemRt pLst);
        SetCreditControlTmpCreditRp SetCreditControlTmpCredit(SetCreditControlTmpCreditRt pLst);

        GetCreditControlFilterSetRp GetCreditControlFilterSet(GetCreditControlFilterSetRt pRt);
        Task<GetCreditControlAgentListByFilterSetRp> GetCreditControlAgentListByFilterSet(GetCreditControlAgentListByFilterSetRt pRt);
        GetCreditControlCreditSumRp GetCreditControlCreditSum(GetCreditControlCreditSumRt pRt);

        GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt);

        GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt);

        Task<GetAgentFollowGroupDetailRp> GetAgentFollowGroupDetail(string pAgentCodeIn);

        GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt);
        GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt);
        Task<GetAgentSummary_CapitalTran_DtlRp> GetAgentSummary_CapitalTran_DtlAsync(GetAgentSummary_CapitalTran_DtlRt pRt);

        Task<GetDocumentByRefRidRp> GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        Task<GetCreditControlAppointmentRp> GetCreditControlAppointmentAsync(GetCreditControlAppointmentRt pRt);

        SetCreditControlAppointmentRp SetCreditControlAppointment(SetCreditControlAppointmentRt pLst);

        Task<GetCreditControlAppointment_ByRowIDRp> GetCreditControlAppointment_ByRowIDAsync(GetByRowIdRt pRowID);
        Task<GetLyncsonReportRp> GetLyncsonReport(GetLyncsonReportRt pRt);
        Task<GetLyncsonReportLstRp> GetLyncsonReportLst(GetLyncsonReportLstRt pRt);
        Task<SetLyncsonReportRp> SetLyncsonReport(SetLyncsonReportRt pRt);
        Task<ActionLyncsonReportRp> ActionLyncsonReport(ActionLyncsonReportRt pRt);
        Task<GetBFTranOutstanding_ByAgentCodeInRp> GetBFTranOutstanding_ByAgentCodeInAsync(GetBFTranOutstanding_ByAgentCodeInRt pRt);
        GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt);
        Task<GetAgentFollowRp> GetAgentFollowAsync(GetAgentFollowRt pRt);

        GetCreditControlAgentFollowRp GetCreditControlAgentFollow(GetCreditControlAgentFollowRt pRt);

        GetTeamMemberList_CreditControlRp GetTeamMemberList_CreditControl(GetTeamMemberList_CreditControlRt pRt);

        Task<GetCreditControlAgentFollowRp> GetCreditControlAgentFollowAsync(GetCreditControlAgentFollowRt pRt);

        Task<GetAgentFollowDtl_ByAgentCodeInRp> GetAgentFollowDtl_ByAgentCodeInAsync(GetAgentFollowDtl_ByAgentCodeInRt pRt);
        Task<GetCreditControlAgentFollowDtl_ByAgentCodeInRp> GetCreditControlAgentFollowDtl_ByAgentCodeInAsync(GetCreditControlAgentFollowDtl_ByAgentCodeInRt pRt);
    }
}
