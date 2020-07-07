using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;

namespace RollsMary.WebAPI.SUN.DomainService.PenaltyApplication {
    public interface IPenaltyApplicationRepository {
        GetPenaltyApplicationResultRp RetrievePenaltyApplicationBy(long pRowID, long pUserID);
        GetAgentLatestPenaltyApplicationResultRp RetrieveAgentLatestPenaltyApplicationBy(string pAgentCodeIn);
    }
}