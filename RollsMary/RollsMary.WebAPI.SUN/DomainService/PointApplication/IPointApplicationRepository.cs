using RollsMary.WebAPI.SUN.Models.ApiPointApplication;

namespace RollsMary.WebAPI.SUN.DomainService.PointApplication {
    public interface IPointApplicationRepository {
        GetPointApplicationResultRp RetrievePointApplicationBy(long pRowID, long pUserID);
        GetAgentLatestPointApplicationResultRp RetrieveAgentLatestPointApplicationBy(string pAgentCodeIn);
    }
}