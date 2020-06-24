using RollsMary.WebAPI.SUN.Models.ApiShareApplication;

namespace RollsMary.WebAPI.SUN.DomainService.ShareApplication {
    public interface IShareApplicationRepository {
        GetShareApplicationResultRp RetrieveShareApplicationBy(long pRowID, long pUserID);
        GetShareApplicationPreloadDataResultRp RetrieveShareApplicationPreloadDataBy(long pUserRID, string pAgentCodeIn, string pCurrCode);
        GetAgentLatestShareApplicationResultRp RetrieveAgentLatestShareApplicationBy(string pAgentCodeIn);
    }
}