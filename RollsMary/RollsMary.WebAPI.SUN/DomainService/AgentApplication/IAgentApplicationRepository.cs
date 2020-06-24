using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.DomainService.AgentApplication {
    public interface IAgentApplicationRepository {
        Tuple<bool, List<GetAgentApplicationTotalItemRp>> RetrieveAgentApplicationTotalByStatus(long pUserID, string pSubRecTypes, string pRecStatusKeys, string pKeywords);

        Tuple<int, List<GetAgentApplicationListItemRp>> RetrieveAgentApplicationListByStatus(long pUserID, string pSubRecTypes, string pRecStatusKeys, string pKeywords, int pPage, int pPageSize);

        GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp RetrieveReturnedCommissionAndPenaltyApplicationPreloadDataBy(string pAgentCodeIn, CreditControlExt.RecType pCreditControlExtRecType);

        SetAgentApplicationRp SetAgentApplication(long? pRowID, Share.Global.Constants.AgentApplication.RecType pRecType, long executedBy, string pAgentCodeIn, char? pRecStatus, Share.Global.Constants.AgentApplication.SubRecType? pSubRecType, string pAppliedReason, string pExaminedReason, string pDeptRemark, char pActionType, bool pIsExamined, int pMainCompNo, string pIndividualJson, string pDtlJson);
    }
}