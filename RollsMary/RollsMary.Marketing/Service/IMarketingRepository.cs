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
    }
}
