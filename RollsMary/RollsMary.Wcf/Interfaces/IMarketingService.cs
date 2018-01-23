//using RollsMary.Data.RequestModels.Marketing;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marketing;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Marketing;
//using RollsMary.Wcf.ResponseModels.Marketing;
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
    }
}