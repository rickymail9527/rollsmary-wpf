using RollsMary.WebAPI.SUN.Models.ApiAgent;
using System;

namespace RollsMary.WebAPI.SUN.DomainService.Agent {
    public interface IAgentRepository {
        GetAgentAchievementSummaryDBResult RetrieveAgentAchievementSummary(string pAgentCodeIn, string pShowSubLevel, string pLocation, string pShowTypes, DateTime pMinYearMthDate, DateTime pMaxYearMthDate, string pAmountTypes);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
        string GetCageCodeInBy(int pCageCompNo);
    }
}