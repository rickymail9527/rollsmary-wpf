using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;

namespace RollsMary.WebAPI.SUN.DomainService.PenaltyApplication {
    public interface IPenaltyApplicationService {
        GetPenaltyApplicationResultRp RetrievePenaltyApplicationBy(long pRowID, long pUserID);

        GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp RetrievePenaltyApplicationPreloadDataBy(string pAgentCodeIn);

        GetAgentLatestPenaltyApplicationResultRp RetrieveAgentLatestPenaltyApplicationBy(string pAgentCodeIn);

        SetAgentApplicationRp CreatePenaltyApplication(long pExecutedBy, string pAgentCodeIn, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExaminePenaltyApplication(long? rowID, long pExecutedBy, char? pRecStatus, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelPenaltyApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitPenaltyApplication(long? rowID, long pExecutedBy, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetPenaltyApplication(long? rowID, long pExecutedBy, char? pRecStatus, PenaltyApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}