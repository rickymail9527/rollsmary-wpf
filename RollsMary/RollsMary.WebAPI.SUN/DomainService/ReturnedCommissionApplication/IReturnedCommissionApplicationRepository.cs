using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication {
    public interface IReturnedCommissionApplicationRepository {
        GetReturnedCommissionApplicationResultRp RetrieveReturnedCommissionApplicationBy(long pRowID, long pUserID);
        GetReturnedCommissionApplicationPreloadDataResultRp RetrieveReturnedCommissionApplicationPreloadDataBy(string pAgentCodeIn);
        GetAgentLatestReturnedCommissionApplicationResultRp RetrieveAgentLatestReturnedCommissionApplicationBy(string pAgentCodeIn);
    }
}