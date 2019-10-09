using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;

namespace RollsMary.WebAPI.SUN.DomainService.Agent
{
    public interface IAgentRepository
    {
        GetAgentAchievementSummaryDBResult RetrieveAgentAchievementSummary(string pAgentCodeIn, string pShowSubLevel, string pLocation, Func<string, bool> pLimitedAmtTypeRange, Func<string, bool> pCheckTranRecordsDateNotExpireMaxPreviousMonths);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
        string GetCageCodeInBy(int pCageCompNo);
    }
}