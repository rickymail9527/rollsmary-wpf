using RollsMary.Marketing.MarketingService;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Service {
    public interface IMarketingRepository {

        Task<GetAgent_MDMonthlyReportRp> GetAgent_MDMonthlyReportAsync(GetAgent_MDMonthlyReportRt pRt);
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
    }
}
