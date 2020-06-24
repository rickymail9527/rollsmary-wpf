using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;

namespace RollsMary.WebAPI.SUN.DomainService.PointApplication {
    public interface IPointApplicationService {
        GetPointApplicationResultRp RetrievePointApplicationBy(long pRowID, long pUserID);

        GetAgentLatestPointApplicationResultRp RetrieveAgentLatestPointApplicationBy(string pAgentCodeIn);

        SetAgentApplicationRp CreatePointApplication(long pExecutedBy, string pAgentCodeIn, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp ExaminePointApplication(long? rowID, long pExecutedBy, char? pRecStatus, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);

        SetAgentApplicationRp CancelPointApplication(long? rowID, long pExecutedBy);

        SetAgentApplicationRp ResubmitPointApplication(long? rowID, long pExecutedBy, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason);

        SetAgentApplicationRp SetPointApplication(long? rowID, long pExecutedBy, char? pRecStatus, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason);
    }
}