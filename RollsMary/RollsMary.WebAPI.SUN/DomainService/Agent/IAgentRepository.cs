using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgent.Domain;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.Agent {
    public interface IAgentRepository {
        GetAgentAchievementSummaryDBResult RetrieveAgentAchievementSummary(string pAgentCodeIn, string pShowSubLevel, string pLocation, string pShowTypes, DateTime pMinYearMthDate, DateTime pMaxYearMthDate, string pAmountTypes);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
        string GetCageCodeInBy(int pCageCompNo);
        GetAgentOtherContactsListRp RetrieveAgentOtherContactsList(string pAgentCodeIn);
        SetAgentOtherContactsRp SetAgentOtherContacts(List<SetAgentOtherContactsInput> pRequestList, int pMainCompNo, long? pUpdBy);
    }
}