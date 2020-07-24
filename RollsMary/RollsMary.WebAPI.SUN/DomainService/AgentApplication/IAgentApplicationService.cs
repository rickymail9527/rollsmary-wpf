using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System;
using System.Collections.Generic;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.DomainService.AgentApplication {
    public interface IAgentApplicationService {
        List<GetAgentApplicationTotalItemRp> RetrieveAgentApplicationTotalByStatus(long pUserID, List<SubRecType> pSubRecTypes, AgentApplicationStatus? pRecStatusKey, string pKeywords);

        Tuple<int, List<GetAgentApplicationListItemRp>> RetrieveAgentApplicationListByStatus(long pUserID, List<SubRecType> pSubRecTypes, List<AgentApplicationStatus> pRecStatusKeys, string pKeywords, int pPage, int pPageSize);
    }
}
