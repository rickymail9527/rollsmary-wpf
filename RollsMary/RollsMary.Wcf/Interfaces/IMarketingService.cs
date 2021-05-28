using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marketing;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Marketing;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IService1" in both code and config file together.
    [ServiceContract]
    public interface IMarketingService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/string GetTest()")]
        string GetTest();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_MDMonthlyReport")]
        GetAgent_MDMonthlyReportRp GetAgent_MDMonthlyReport(GetAgent_MDMonthlyReportRt pRt);

        //2021-05-27 kim
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentByAgentCodeUC_MD")]
        GetAgentByAgentCodeUCRp_MD GetAgentByAgentCodeUC_MD(GetAgentByAgentCodeUCRt_MD pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeam_MDMonthlyReport")]
        GetTeam_MDMonthlyReportRp GetTeam_MDMonthlyReport(GetTeam_MDMonthlyReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamTarget_MDMonthlyReport")]
        GetTeamTarget_MDMonthlyReportRp GetTeamTarget_MDMonthlyReport(GetTeamTarget_MDMonthlyReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamRolling_MDMonthlyReport")]
        GetTeamRolling_MDMonthlyReportRp GetTeamRolling_MDMonthlyReport(GetTeamRolling_MDMonthlyReportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDWinLossInfo")]
        GetMDWinLossInfoRp GetMDWinLossInfo(GetMDWinLossInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDWinLossMthDtlRp")]
        GetMDWinLossMthDtlRp GetMDWinLossMthDtl(GetMDWinLossInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentCredit_AgentCodeIn")]
        GetMDAgentCredit_AgentCodeInRp GetMDAgentCredit_AgentCodeIn(GetMDAgentCredit_AgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GenAccessToken")]
        ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ExcelExport")]
        ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMD")]
        GetAgentMDRp GetAgentMD(GetAgentMDRt pRt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentMD")]
        SetAgentMDRp SetAgentMD(SetAgentMDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTripList")]
        GetTripListRp GetTripList(GetTripListRt pRt);

        //GetTrip_ByRowID
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTrip_ByRowID")]
        GetTrip_ByRowIDRp GetTrip_ByRowID(GetByRowIdRt pRt);

        //GetTripDtlLst_ByTripRid
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTripDtlLst_ByTripRid")]
        GetTripDtlLst_ByTripRidRp GetTripDtlLst_ByTripRid(GetTripDtlLst_ByTripRidRt pRt);

        //SetProcessTrip(SetProcessTripRt pRt
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessTrip")]
        ResponseModels.SetBaseRp SetProcessTrip(SetProcessTripRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTripDtl")]
        ResponseModels.SetBaseRp SetTripDtl(SetTripDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTripDtl")]
        GetTripDtlRp GetTripDtl(GetTripDtlRt pRt);

        #region "MD 客戶數據分析"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis")]
        GetMD_AgentDataAnalysisRp GetMD_AgentDataAnalysis(GetMD_AgentDataAnalysisRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentRollingAndWinLossRank")]
        GetMD_AgentRollingAndWinLossRankRp GetMD_AgentRollingAndWinLossRank(GetMD_AgentRollingAndWinLossRankRt pRt);


        #endregion "MD 客戶數據分析"

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCalendarInfoList_ByTripRid")]
        GetCalendarInfoList_ByTripRidRp GetCalendarInfoList_ByTripRid(GetCalendarInfoList_ByTripRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamList_Marketing")]
        GetTeamList_MarketingRp GetTeamList_Marketing(GetTeamList_MarketingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_Marketing")]
        GetTeamMemberList_MarketingRp GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ActiveRpt")]
        RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentFollowMovement")]
        GetMDAgentFollowMovementRp GetMDAgentFollowMovement(GetMDAgentFollowMovementRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentFollowMovementDtl")]
        GetMDAgentFollowMovementDtlRp GetMDAgentFollowMovementDtl(GetMDAgentFollowMovementDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentFollowMovement_ByRowID")]
        GetMDAgentFollowMovement_ByRowIDRp GetMDAgentFollowMovement_ByRowID(GetMDAgentFollowMovement_ByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMDAgentFollowMovement")]
        ResponseModels.SetBaseRp SetProcessMDAgentFollowMovement(SetProcessMDAgentFollowMovementRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMDAgentFollowMovement")]
        ResponseModels.SetBaseRp SetProcessMDAgentFollowMovementDtl(SetProcessMDAgentFollowMovementDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamListByUsrId")]
        GetTeamListByUsrIdRp GetTeamListByUsrId(GetTeamListByUsrIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentLocationDataAnalysis")]
        GetMD_AgentLocationDataAnalysisRp GetMD_AgentLocationDataAnalysis(GetMD_AgentLocationDataAnalysisRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentLocationDataAnalysisDtl")]
        GetMD_AgentLocationDataAnalysisDtlRp GetMD_AgentLocationDataAnalysisDtl(GetMD_AgentLocationDataAnalysisDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentFollowMovementDtl_Import")]
        GetMDAgentFollowMovementDtl_ImportRp GetMDAgentFollowMovementDtl_Import(GetMDAgentFollowMovementDtl_ImportRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentSpecialIdentityDataAnalysis")]
        GetMD_AgentSpecialIdentityDataAnalysisRp GetMD_AgentSpecialIdentityDataAnalysis();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_Agent")]
        GetMD_AgentDataAnalysis_V2_Top_AgentRp GetMD_AgentDataAnalysis_V2_Top_Agent(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_UserInfo")]
        GetMD_AgentDataAnalysis_V2_Top_UserInfoRp GetMD_AgentDataAnalysis_V2_Top_UserInfo(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Marker")]
        GetMD_AgentDataAnalysis_V2_MarkerRp GetMD_AgentDataAnalysis_V2_Marker(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_Marker")]
        GetMD_AgentDataAnalysis_V2_Top_MarkerRp GetMD_AgentDataAnalysis_V2_Top_Marker(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_PlaceIn")]
        GetMD_AgentDataAnalysis_V2_Top_PlaceInRp GetMD_AgentDataAnalysis_V2_Top_PlaceIn(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_PlaceIn")]
        GetMD_AgentDataAnalysis_V2_PlaceInRp GetMD_AgentDataAnalysis_V2_PlaceIn(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_Achieve")]
        GetMD_AgentDataAnalysis_V2_Top_AchieveRp GetMD_AgentDataAnalysis_V2_Top_Achieve(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Achieve")]
        GetMD_AgentDataAnalysis_V2_AchieveRp GetMD_AgentDataAnalysis_V2_Achieve(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_Contact")]
        GetMD_AgentDataAnalysis_V2_Top_ContactRp GetMD_AgentDataAnalysis_V2_Top_Contact(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_AccountStructure")]
        GetMD_AgentDataAnalysis_V2_AccountStructureRp GetMD_AgentDataAnalysis_V2_AccountStructure(GetMD_AgentDataAnalysis_V2_AccountStructureRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_AgentChange")]
        GetMD_AgentDataAnalysis_V2_AgentChangeRp GetMD_AgentDataAnalysis_V2_AgentChange(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Location")]
        GetMD_AgentDataAnalysis_V2_LocationRp GetMD_AgentDataAnalysis_V2_Location(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Contact")]
        GetMD_AgentDataAnalysis_V2_ContactRp GetMD_AgentDataAnalysis_V2_Contact(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_KPI")]
        GetMD_AgentDataAnalysis_V2_Top_KPIRp GetMD_AgentDataAnalysis_V2_Top_KPI(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_KPI_V2")]
        GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp GetMD_AgentDataAnalysis_V2_Top_KPI_V2(GetMD_AgentDataAnalysis_V2Rt rt);



        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_NoOfDays")]
        GetMD_AgentDataAnalysis_V2_NoOfDaysRp GetMD_AgentDataAnalysis_V2_NoOfDays(GetMD_AgentDataAnalysis_V2Rt rt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Product")]
        GetMD_AgentDataAnalysis_V2_ProductRp GetMD_AgentDataAnalysis_V2_Product(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Credit")]
        GetMD_AgentDataAnalysis_V2_CreditRp GetMD_AgentDataAnalysis_V2_Credit(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Appointment")]
        GetMD_AgentDataAnalysis_V2_AppointmentRp GetMD_AgentDataAnalysis_V2_Appointment(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamList_MDD_V2")]
        GetMDTeamList_MDD_V2Rp GetMDTeamList_MDD_V2(GetMDTeamList_MDD_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_TeamGroup")]
        GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp GetMD_AgentDataAnalysis_V2_Manage_TeamGroup(GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio")]
        GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo")]
        GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamMemberList_MDD_V2")]
        GetMDTeamMemberList_MDD_V2Rp GetMDTeamMemberList_MDD_V2(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Meeting")]
        GetMD_AgentDataAnalysis_V2_Manage_MeetingRp GetMD_AgentDataAnalysis_V2_Manage_Meeting(GetMD_AgentDataAnalysis_V2Rt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_TeamCompare")]
        GetMD_AgentDataAnalysis_V2_TeamCompareRp GetMD_AgentDataAnalysis_V2_TeamCompare(GetMD_AgentDataAnalysis_V2Rt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Dinner")]
        GetMD_AgentDataAnalysis_V2_Manage_DinnerRp GetMD_AgentDataAnalysis_V2_Manage_Dinner(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_MDD")]
        GetTeamMemberList_MDDRp GetTeamMemberList_MDD(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Top_KPI")]
        GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp GetMD_AgentDataAnalysis_V2_Manage_Top_KPI(GetMD_AgentDataAnalysis_V2Rt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_AccountStructure")]
        GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp GetMD_AgentDataAnalysis_V2_Manage_AccountStructure(GetMD_AgentDataAnalysis_V2Rt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_AgentChange")]
        GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp GetMD_AgentDataAnalysis_V2_Manage_AgentChange(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamContact")]
        GetMDTeamContactRp GetMDTeamContact(GetMDTeamContactRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDTeamContactByTeam")]
        GetMDTeamContactByTeamRp GetMDTeamContactByTeam(GetMDTeamContactByTeamRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleTargetLst_ByHeader")]
        GetRoleTargetLst_ByHeaderRp GetRoleTargetLst_ByHeader(GetRoleTargetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRoleTargetDtl")]
        GetRoleTargetDtlRp GetRoleTargetDtl(GetRoleTargetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetRoleTargetSet")]
        SetRoleTargetSetRp SetRoleTargetSet(SetRoleTargetSetRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCRMContactTranLst")]
        GetCRMContactTranLstRp GetCRMContactTranLst(GetCRMContactTranLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentLang")]
        GetAgentLangRp GetAgentLang(RollsMary.Data.RequestModels.OnlyBaseRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentTypeIdentityLst")]
        GetAgentTypeIdentityLstRp GetAgentTypeIdentityLst(GetAgentTypeIdentityLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsr_ByRowId")]
        GetUsr_ByRowIDRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgent_ByKey")]
        GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEAgentMDLst")]
        GetEAgentMDLstRp GetEAgentMDLst(GetEAgentMDLstRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEAgentMDInfo")]
        GetEAgentMDInfoRp GetEAgentMDInfo(GetEAgentMDInfoRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEAgentMDCompInfo")]
        GetEAgentMDCompInfoRp GetEAgentMDCompInfo(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEAgentMDOtherInfo")]
        GetEAgentMDOtherInfoRp GetEAgentMDOtherInfo(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentMDTel")]
        GetAgentMDTelRp GetAgentMDTel(GetAgentMDTelRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessEAgentMD")]
        SetProcessEAgentMDRp SetProcessEAgentMD(SetProcessEAgentMDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEAgentLastRecord")]
        GetEAgentLastRecordRp GetEAgentLastRecord(GetEAgentLastRecordRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByRefRid")]
        GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDocumentByCategoryType_Marketing")]
        GetDocumentByCategoryType_MarketingRp GetDocumentByCategoryType_Marketing(GetDocumentByCategoryType_MarketingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetDocument_Marketing")]
        SetDocument_MarketingRp SetDocument_Marketing(SetDocument_MarketingRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Manage_Contact")]
        GetMD_AgentDataAnalysis_V2_Manage_ContactRp GetMD_AgentDataAnalysis_V2_Manage_Contact(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEReturnMCommSet")]
        GetEReturnMCommSetRp GetEReturnMCommSet(GetEReturnMCommSetRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetEReturnMCommSet")]
        SetEReturnMCommSetRp SetEReturnMCommSet(SetEReturnMCommSetRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_MarkerComm")]
        GetMD_AgentDataAnalysis_V2_MarkerCommRp GetMD_AgentDataAnalysis_V2_MarkerComm(GetMD_AgentDataAnalysis_V2_MarkerCommRt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_Top_MarkerComm")]
        GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp GetMD_AgentDataAnalysis_V2_Top_MarkerComm(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetLinkEAgentMD")]
        SetLinkEAgentMDRp SetLinkEAgentMD(SetLinkEAgentMDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio")]
        GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio(GetMD_AgentDataAnalysis_V2Rt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMD_AgentDataAnalysis_V2_AppointDinner")]
        GetMD_AgentDataAnalysis_V2_AppointDinnerRp GetMD_AgentDataAnalysis_V2_AppointDinner(GetMD_AgentDataAnalysis_V2Rt rt);


        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetReturnMCommSetUsr")]
        GetReturnMCommSetUsrRp GetReturnMCommSetUsr(GetReturnMCommSetUsrRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetReturnMCommSetUsr")]
        SetReturnMCommSetUsrRp SetReturnMCommSetUsr(SetReturnMCommSetUsrRt rt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUsrFilter")]
        GetUsrFilterRp GetUsrFilter(GetUsrFilterRt rt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetSpecifyDinner")]
        GetSpecifyDinnerRp GetSpecifyDinner(GetSpecifyDinnerRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/SetSpecifyDinner")]
        SetSpecifyDinnerRp SetSpecifyDinner(SetSpecifyDinnerRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetKPIReturnMCommSet")]
        GetKPIReturnMCommSetRp GetKPIReturnMCommSet(GetKPIReturnMCommSetRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetTeamMemberList_ByDeptCode")]
        GetTeamMemberList_ByDeptCodeRp GetTeamMemberList_ByDeptCode(GetTeamMemberList_ByDeptCodeRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetAgentFollowByIsComm")]
        GetAgentFollowByIsCommRp GetAgentFollowByIsComm(GetAgentFollowByIsCommRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetKPICommSet")]
        GetKPICommSetRp GetKPICommSet(GetKPICommSetRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/SetKPICommSet")]
        SetKPICommSetRp SetKPICommSet(SetKPICommSetRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetKPIRoleCommSet")]
        GetKPIRoleCommSetRp GetKPIRoleCommSet(GetKPIRoleCommSetRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetKPITeamTargetLst")]
        GetKPITeamTargetLstRp GetKPITeamTargetLst(GetKPITeamTargetLstRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetKPITeamTargetDtl")]
        GetKPITeamTargetDtlRp GetKPITeamTargetDtl(GetKPITeamTargetLstRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/SetKPITeamTarget")]
        SetKPITeamTargetRp SetKPITeamTarget(SetKPITeamTargetRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetGiftLst")]
        GetGiftLstRp GetGiftLst(GetGiftLstRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/GetVIPAgentFollowMovementDtl_Import")]
        GetVIPAgentFollowMovementDtl_ImportRp GetVIPAgentFollowMovementDtl_Import(GetVIPAgentFollowMovementDtl_ImportRt pRt);

        [WebInvoke(Method = "POST", UriTemplate = "/SetAgentFollowInfoByDate")]
        SetAgentFollowInfoByDateRp SetAgentFollowInfoByDate(SetAgentFollowInfoByDateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMDAgentFollowMovementDtl_ImportV2")]
        GetMDAgentFollowMovementDtl_ImportV2Rp GetMDAgentFollowMovementDtl_ImportV2(GetMDAgentFollowMovementDtl_ImportV2Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessMDAgentFollowMovementV2")]
        ResponseModels.SetBaseRp SetProcessMDAgentFollowMovementDtlV2(SetProcessMDAgentFollowMovementDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEAgentMDCompInfo_ByRowID")]
        GetEAgentMDCompInfoByRowIDRp GetEAgentMDCompInfo_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMemAgentFollowMovementDtl_Import")]
        GetMemAgentFollowMovementDtl_ImportRp GetMemAgentFollowMovementDtl_Import(GetMemAgentFollowMovementDtl_ImportRt pRt);
    }
}
