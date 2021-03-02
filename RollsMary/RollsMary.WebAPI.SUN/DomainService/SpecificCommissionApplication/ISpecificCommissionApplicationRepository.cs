using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;

namespace RollsMary.WebAPI.SUN.DomainService.SpecificCommissionApplication {
    public interface ISpecificCommissionApplicationRepository {
        GetSpecificCommissionApplicationResultRp RetrieveSpecificCommissionApplicationBy(long pRowID, long pUserID);
        GetAgentLatestSpecificCommissionApplicationResultRp RetrieveAgentLatestSpecificCommissionApplicationBy(string pAgentCodeIn);
    }
}