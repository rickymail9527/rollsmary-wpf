using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.Agent {
    public interface IAgentService {
        GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn);
        GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn);
        Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveEAgentDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize);
        GetAgentOtherContactsListRp RetrieveAgentOtherContactsList(string pAgentCodeIn);
        SetAgentOtherContactsRp SetAgentOtherContacts(string pAgentCodeIn, SetAgentOtherContacts[] pAgentOtherContactsList, long pUpdBy);
    }
}