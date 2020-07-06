using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using static RollsMary.Share.Global.Constants.AgentApplication;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public interface ICreditApplicationRepository {
        GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID);
        GetCreditApplicationPreloadDataResultRp RetrieveCreditApplicationPreloadDataBy(string pAgentCodeIn, SubRecType pSubRecType, string pSubType, string pCurrCode);
        GetAgentLatestCreditApplicationResultRp RetrieveAgentLatestCreditApplicationBy(string pAgentCodeIn, SubRecType pSubRecType);
    }
}