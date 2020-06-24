using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;

namespace RollsMary.WebAPI.SUN.DomainService.ShareApplication {
    public interface IShareApplicationService {
        GetShareApplicationResultRp RetrieveShareApplicationBy(long pRowID, long pUserID);

        GetShareApplicationPreloadDataResultRp RetrieveShareApplicationPreloadDataBy(long pUserRID, string pAgentCodeIn, string pCurrCode);

        GetAgentLatestShareApplicationResultRp RetrieveAgentLatestShareApplicationBy(string pAgentCodeIn);

        SetAgentApplicationRp CreateShareApplication(long pExecutedBy, string pAgentCodeIn, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExamineShareApplication(long? rowID, long pExecutedBy, char? pRecStatus, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelShareApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitShareApplication(long? rowID, long pExecutedBy, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetShareApplication(long? rowID, long pExecutedBy, char? pRecStatus, ShareApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}