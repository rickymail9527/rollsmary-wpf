using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication {
    public interface IReturnedCommissionApplicationService {
        GetReturnedCommissionApplicationResultRp RetrieveReturnedCommissionApplicationBy(long pRowID, long pUserID);

        GetReturnedCommissionAndPenaltyApplicationPreloadDataResultRp RetrieveReturnedCommissionApplicationPreloadDataBy(string pAgentCodeIn);

        GetAgentLatestReturnedCommissionApplicationResultRp RetrieveAgentLatestReturnedCommissionApplicationBy(string pAgentCodeIn);

        SetAgentApplicationRp CreateReturnedCommissionApplication(long pExecutedBy, string pAgentCodeIn, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExamineReturnedCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelReturnedCommissionApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitReturnedCommissionApplication(long? rowID, long pExecutedBy, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetReturnedCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, ReturnedCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}