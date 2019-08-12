using RollsMary.WebAPI.SUN.Models.ApiAgent;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public interface IAgentService
    {
        GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
    }
}