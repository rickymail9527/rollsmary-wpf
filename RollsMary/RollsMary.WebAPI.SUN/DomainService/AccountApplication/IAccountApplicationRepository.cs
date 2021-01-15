using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;

namespace RollsMary.WebAPI.SUN.DomainService.AccountApplication {
    public interface IAccountApplicationRepository {
        GetAccountApplicationResultRp RetrieveAccountApplicationBy(long pRowID, long pUserID);
        GetAgentLatestAccountApplicationResultRp RetrieveAgentLatestAccountApplicationBy(string pAgentCodeIn);
    }
}