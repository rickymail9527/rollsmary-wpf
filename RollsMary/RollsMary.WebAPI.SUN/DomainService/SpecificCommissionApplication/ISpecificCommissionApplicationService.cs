using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;

namespace RollsMary.WebAPI.SUN.DomainService.SpecificCommissionApplication {
    public interface ISpecificCommissionApplicationService {
        GetSpecificCommissionApplicationResultRp RetrieveSpecificCommissionApplicationBy(long pRowID, long pUserID);

        GetAgentLatestSpecificCommissionApplicationResultRp RetrieveAgentLatestSpecificCommissionApplicationBy(string pAgentCodeIn);

        SetAgentApplicationRp CreateSpecificCommissionApplication(long pExecutedBy, string pAgentCodeIn, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExamineSpecificCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelSpecificCommissionApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitSpecificCommissionApplication(long? rowID, long pExecutedBy, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetSpecificCommissionApplication(long? rowID, long pExecutedBy, char? pRecStatus, SpecificCommissionApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}