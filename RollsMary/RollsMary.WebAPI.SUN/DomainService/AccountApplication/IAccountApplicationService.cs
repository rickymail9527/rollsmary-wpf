using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;

namespace RollsMary.WebAPI.SUN.DomainService.AccountApplication {
    public interface IAccountApplicationService {
        GetAccountApplicationResultRp RetrieveAccountApplicationBy(long pRowID, long pUserID);

        GetAgentLatestAccountApplicationResultRp RetrieveAgentLatestAccountApplicationBy(string pAgentCodeIn);

        SetAgentApplicationRp CreateAccountApplication(long pExecutedBy, string pAgentCodeIn, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExamineAccountApplication(long? rowID, long pExecutedBy, char? pRecStatus, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelAccountApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitAccountApplication(long? rowID, long pExecutedBy, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetAccountApplication(long? rowID, long pExecutedBy, char? pRecStatus, AccountApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}