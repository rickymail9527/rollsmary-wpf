using CRM.Agent.AgentService;
using RollsMary.Share.Global.Constants;
using System.Threading.Tasks;

namespace CRM.Agent.Service {
    public interface IAgentRepository {

        #region Account Relationships Analysis
        ActionAccountRelationshipsAnalysisRp ActionAccountRelationshipsAnalysis(ActionAccountRelationshipsAnalysisRt ActionAccountRelationshipsAnalysisRt, ActionType type);
        GetDownlineSettingsRp GetDownlineSettings(GetDownlineSettingsRt pRt);
        GetAccountAnalysisRp GetAccountAnalysis(GetAccountAnalysisRt pRt);
        GetAccountAnalysisAgentInfoRp GetAccountAnalysisAgentInfo(GetAccountAnalysisAgentInfoRt pRt);
        GetAccountAnalysisAgentRollingRp GetAccountAnalysisAgentRolling(GetAccountAnalysisAgentRollingRt pRt);
        GetAccountRelationshipAnalysisLstRp GetAccountRelationshipAnalysisLst(GetAccountRelationshipAnalysisLstRt pRt);
        Task<GetAccountRelationshipAnalysisLstRp> GetAccountRelationshipAnalysisLstAsync(GetAccountRelationshipAnalysisLstRt pRt);
        #endregion

        #region Alteration Of Share

        GetAlterationOfShareRp GetAlterationOfShare(GetAlterationOfShareRt pRt);

        SetAlterationOfShareRp SetAlterationOfShare(SetAlterationOfShareRt pRt, ActionType type);

        #endregion
        GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger_Agent(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt);
        GetUsers_ByDeptRp GetUsers_ByDept_Agent(GetUsers_ByDeptRt pRt);
    }
}
