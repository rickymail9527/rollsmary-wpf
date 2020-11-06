using RollsMary.Marketing.MarketingService;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Service {
    public interface IMarketingRepository {
        Task<GetAgent_MDMonthlyReportRp> GetAgent_MDMonthlyReportAsync(GetAgent_MDMonthlyReportRt pRt);
        Task<GetAgentFollowByIsCommRp> GetAgentFollowByIsComm(GetAgentFollowByIsCommRt pRt);
        Task<GetTeamMemberList_ByDeptCodeRp> GetTeamMemberList_ByDeptCode(GetTeamMemberList_ByDeptCodeRt pRt);
        Task<GetTeam_MDMonthlyReportRp> GetTeam_MDMonthlyReportAsync(GetTeam_MDMonthlyReportRt pRt);
        Task<GetTeamTarget_MDMonthlyReportRp> GetTeamTarget_MDMonthlyReportAsync(GetTeamTarget_MDMonthlyReportRt pRt);
        Task<GetTeamRolling_MDMonthlyReportRp> GetTeamRolling_MDMonthlyReportAsync(GetTeamRolling_MDMonthlyReportRt pRt);
        Task<GetMDWinLossInfoRp> GetMDWinLossInfoAsync(GetMDWinLossInfoRt pRt);
        Task<GetMDWinLossMthDtlRp> GetMDWinLossMthDtlAsync(GetMDWinLossInfoRt pRt);
        Task<GetMDAgentCredit_AgentCodeInRp> GetMDAgentCredit_AgentCodeInAsync(GetMDAgentCredit_AgentCodeInRt pRt);
        Task<GenAccessTokenRp> GenAccessToken(string pRt);
        Task<GetExcelExportRp> GetExcelExport(string pToken);
        Task<GetAgentMDRp> GetAgentMDAsync(GetAgentMDRt pRt);
        Task<SetAgentMDRp> SetAgentMDAsync(SetAgentMDRt pRt);
        Task<SetAgentFollowInfoByDateRp> SetAgentFollowInfoByDate(SetAgentFollowInfoByDateRt pRt);
        Task<GetTripListRp> GetTripList(GetTripListRt pRt);
        Task<GetTrip_ByRowIDRp> GetTrip_ByRowID(GetByRowIdRt pRt);
        Task<GetTripDtlLst_ByTripRidRp> GetTripDtlLst_ByTripRid(GetTripDtlLst_ByTripRidRt pRt);
        Task<SetBaseRp> SetProcessTrip(SetProcessTripRt pRt);
        Task<SetBaseRp> SetTripDtl(SetTripDtlRt pRt);
        Task<GetTripDtlRp> GetTripDtl(GetTripDtlRt pRt);
        Task<GetMD_AgentDataAnalysisRp> GetMD_AgentDataAnalysis(GetMD_AgentDataAnalysisRt pRt);
        Task<GetMD_AgentRollingAndWinLossRankRp> GetMD_AgentRollingAndWinLossRank(GetMD_AgentRollingAndWinLossRankRt pRt);
        Task<GetCalendarInfoList_ByTripRidRp> GetCalendarInfoList_ByTripRid(GetCalendarInfoList_ByTripRidRt pRt);
        Task<GetActiveRptRp> GetActiveReport(string pToken);
        Task<GetTeamList_MarketingRp> GetTeamList_MarketingAsync(GetTeamList_MarketingRt pRt);
        Task<GetTeamMemberList_MarketingRp> GetTeamMemberList_MarketingAsync(GetTeamMemberList_MarketingRt pRt);
        GetTeamList_MarketingRp GetTeamList_Marketing(GetTeamList_MarketingRt pRt);
        GetTeamMemberList_MarketingRp GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt);
        Task<GetMDAgentFollowMovementRp> GetMDAgentFollowMovementAsync(GetMDAgentFollowMovementRt pRt);
        Task<GetMDAgentFollowMovementDtlRp> GetMDAgentFollowMovementDtlAsync(GetMDAgentFollowMovementDtlRt pRt);
        Task<GetMDAgentFollowMovement_ByRowIDRp> GetMDAgentFollowMovement_ByRowIDAsync(GetMDAgentFollowMovement_ByRowIDRt pRt);
        Task<SetBaseRp> SetProcessMDAgentFollowMovement(SetProcessMDAgentFollowMovementRt pRt);
        Task<SetBaseRp> SetProcessMDAgentFollowMovementDtl(SetProcessMDAgentFollowMovementDtlRt pRt);
        Task<GetTeamListByUsrIdRp> GetTeamListByUsrId(GetTeamListByUsrIdRt pRt);
        Task<GetMD_AgentLocationDataAnalysisRp> GetMD_AgentLocationDataAnalysis(GetMD_AgentLocationDataAnalysisRt pRt);
        Task<GetMD_AgentLocationDataAnalysisDtlRp> GetMD_AgentLocationDataAnalysisDtl(GetMD_AgentLocationDataAnalysisDtlRt pRt);
        Task<GetMDAgentFollowMovementDtl_ImportRp> GetMDAgentFollowMovementDtl_ImportAsync(GetMDAgentFollowMovementDtl_ImportRt pRt);
        Task<GetMD_AgentSpecialIdentityDataAnalysisRp> GetMD_AgentSpecialIdentityDataAnalysisAsync();
        Task<GetMD_AgentDataAnalysis_V2_PlaceInRp> GetMD_AgentDataAnalysis_V2_PlaceInAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_PlaceInRp> GetMD_AgentDataAnalysis_V2_Top_PlaceInAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_AchieveRp> GetMD_AgentDataAnalysis_V2_AchieveAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_AchieveRp> GetMD_AgentDataAnalysis_V2_Top_AchieveAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_MarkerRp> GetMD_AgentDataAnalysis_V2_MarkerAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_MarkerRp> GetMD_AgentDataAnalysis_V2_Top_MarkerAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_UserInfoRp> GetMD_AgentDataAnalysis_V2_Top_UserInfoAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_AgentRp> GetMD_AgentDataAnalysis_V2_Top_AgentAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_ContactRp> GetMD_AgentDataAnalysis_V2_Top_ContactAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_AccountStructureRp> GetMD_AgentDataAnalysis_V2_AccountStructureAsync(GetMD_AgentDataAnalysis_V2_AccountStructureRt rt);
        Task<GetMD_AgentDataAnalysis_V2_AgentChangeRp> GetMD_AgentDataAnalysis_V2_AgentChangeAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_LocationRp> GetMD_AgentDataAnalysis_V2_LocationAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_ContactRp> GetMD_AgentDataAnalysis_V2_ContactAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_KPIRp> GetMD_AgentDataAnalysis_V2_Top_KPIAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp> GetMD_AgentDataAnalysis_V2_Top_KPI_V2Async(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_NoOfDaysRp> GetMD_AgentDataAnalysis_V2_NoOfDaysAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_ProductRp> GetMD_AgentDataAnalysis_V2_ProductAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_CreditRp> GetMD_AgentDataAnalysis_V2_CreditAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_AppointmentRp> GetMD_AgentDataAnalysis_V2_AppointmentAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMDTeamList_MDD_V2Rp> GetMDTeamList_MDD_V2Async(GetMDTeamList_MDD_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp> GetMD_AgentDataAnalysis_V2_Manage_TeamGroupAsync(GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt rt);

        Task<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp> GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioAsync(GetMD_AgentDataAnalysis_V2Rt rt);

        Task<GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp> GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoAsync(GetMD_AgentDataAnalysis_V2Rt rt);

        Task<GetMDTeamMemberList_MDD_V2Rp> GetMDTeamMemberList_MDD_V2Async(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_MeetingRp> GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_DinnerRp> GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_TeamCompareRp> GetMD_AgentDataAnalysis_V2_TeamCompareAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetTeamMemberList_MDDRp> GetTeamMemberList_MDDAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp> GetMD_AgentDataAnalysis_V2_Manage_Top_KPIAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp> GetMD_AgentDataAnalysis_V2_Manage_AccountStructureAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp> GetMD_AgentDataAnalysis_V2_Manage_AgentChangeAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMDTeamContactRp> GetMDTeamContact(GetMDTeamContactRt pRt);
        Task<GetMDTeamContactByTeamRp> GetMDTeamContactByTeam(GetMDTeamContactByTeamRt pRt);

        Task<GetRoleTargetLst_ByHeaderRp> GetRoleTargetLst_ByHeaderAsync(GetRoleTargetRt pRt);
        Task<GetRoleTargetDtlRp> GetRoleTargetDtlAsync(GetRoleTargetRt pRt);
        Task<SetRoleTargetSetRp> SetRoleTargetSetAsync(SetRoleTargetSetRt pRt);
        Task<GetCRMContactTranLstRp> GetCRMContactTranLstAsync(GetCRMContactTranLstRt pRt);
        Task<GetAgentLangRp> GetAgentLangAsync();
        Task<GetAgentTypeIdentityLstRp> GetAgentTypeIdentityLstAsync(GetAgentTypeIdentityLstRt pRt);

        Task<GetUsr_ByRowIDRp> GetUsr_ByRowId(long RowID);

        Task<GetAgent_ByKeyRp> GetAgent_ByKey(long? RowID, string agentCode = null);


        Task<GetEAgentMDLstRp> GetEAgentMDLstAsync(GetEAgentMDLstRt pRt);

        GetEAgentMDLstRp GetEAgentMDLst(GetEAgentMDLstRt pRt);

        Task<GetEAgentMDInfoRp> GetEAgentMDInfoAsync(GetEAgentMDInfoRt pRt);

        Task<GetEAgentMDCompInfoRp> GetEAgentMDCompInfoAsync(long RowID);

        Task<GetEAgentMDOtherInfoRp> GetEAgentMDOtherInfoAsync(long RowID);

        Task<GetAgentMDTelRp> GetAgentMDTelAsync(GetAgentMDTelRt pRt);

        Task<SetProcessEAgentMDRp> SetProcessEAgentMDAsync(SetProcessEAgentMDRt pRt);

        Task<GetEAgentLastRecordRp> GetEAgentLastRecordAsync(GetEAgentLastRecordRt pRt);

        Task<GetDocumentByRefRidRp> GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        Task<GetDocumentByCategoryType_MarketingRp> GetDocumentByCategoryType_MarketingAsync(GetDocumentByCategoryType_MarketingRt pGetDocumentByCategoryTypeRt);

        Task<SetDocument_MarketingRp> SetDocumentAsync(SetDocument_MarketingRt pSetDocumentRt);

        Task<GetMD_AgentDataAnalysis_V2_Manage_ContactRp> GetMD_AgentDataAnalysis_V2_Manage_ContactAsync(GetMD_AgentDataAnalysis_V2Rt rt);

        Task<GetEReturnMCommSetRp> GetEReturnMCommSetAsync(GetEReturnMCommSetRt rt);

        SetEReturnMCommSetRp SetEReturnMCommSet(SetEReturnMCommSetRt rt);
        Task<GetMD_AgentDataAnalysis_V2_MarkerCommRp> GetMD_AgentDataAnalysis_V2_MarkerComm(GetMD_AgentDataAnalysis_V2_MarkerCommRt rt);
        Task<GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp> GetMD_AgentDataAnalysis_V2_Top_MarkerCommAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp> GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioAsync(GetMD_AgentDataAnalysis_V2Rt rt);
        Task<SetLinkEAgentMDRp> SetLinkEAgentMDAsync(SetLinkEAgentMDRt pRt);
        Task<GetMD_AgentDataAnalysis_V2_AppointDinnerRp> GetMD_AgentDataAnalysis_V2_AppointDinnerAsync(GetMD_AgentDataAnalysis_V2Rt rt);

        Task<GetReturnMCommSetUsrRp> GetReturnMCommSetUsr(GetReturnMCommSetUsrRt rt);
        SetReturnMCommSetUsrRp SetEReturnMCommSetUsr(SetReturnMCommSetUsrRt rt);
        Task<GetUsrFilterRp> GetUsrFilterAsync(GetUsrFilterRt rt);

        Task<GetSpecifyDinnerRp> GetSpecifyDinnerAsync(GetSpecifyDinnerRt pRt);
        SetSpecifyDinnerRp SetSpecifyDinner(SetSpecifyDinnerRt pRt);

        Task<GetKPIReturnMCommSetRp> GetKPIReturnMCommSetAsync(GetKPIReturnMCommSetRt pRt);
        Task<GetKPICommSetRp> GetKPICommSetAsync(GetKPICommSetRt pRt);
        SetKPICommSetRp SetKPICommSet(SetKPICommSetRt pRt);

        Task<GetKPIRoleCommSetRp> GetKPIRoleCommSetAsync(GetKPIRoleCommSetRt pRt);

        Task<GetKPITeamTargetLstRp> GetKPITeamTargetLstAsync(GetKPITeamTargetLstRt pRt);
        Task<GetKPITeamTargetDtlRp> GetKPITeamTargetDtlAsync(GetKPITeamTargetLstRt pRt);

        Task<SetKPITeamTargetRp> SetKPITeamTargetAsync(SetKPITeamTargetRt pRt);
        Task<GetVIPAgentFollowMovementDtl_ImportRp> GetVIPAgentFollowMovementDtl_ImportAsync(GetVIPAgentFollowMovementDtl_ImportRt pRt);

        Task<GetGiftLstRp> GetGiftLstAsync(GetGiftLstRt pRt);
        Task<GetMDAgentFollowMovementDtl_ImportV2Rp> GetMDAgentFollowMovementDtl_ImportV2Async(GetMDAgentFollowMovementDtl_ImportV2Rt pRt);

        Task<SetBaseRp> SetProcessMDAgentFollowMovementDtlV2(SetProcessMDAgentFollowMovementDtlRt pRt);

        Task<GetEAgentMDCompInfoByRowIDRp> GetEAgentMDCompInfo_ByRowIDAsync(long RowID);

        Task<GetMemAgentFollowMovementDtl_ImportRp> GetMemAgentFollowMovementDtl_ImportAsync(GetMemAgentFollowMovementDtl_ImportRt pRt);
    }
}
