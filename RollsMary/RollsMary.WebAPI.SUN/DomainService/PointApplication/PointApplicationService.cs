using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;

namespace RollsMary.WebAPI.SUN.DomainService.PointApplication {
    public class PointApplicationService : AgentApplicationService, IPointApplicationService {
        private IPointApplicationRepository _pointApplicationRepository;
        public PointApplicationService(IPointApplicationRepository pPointApplicationRepository, IAgentApplicationRepository pAgentApplicationRepository) : base(pAgentApplicationRepository) {
            _pointApplicationRepository = pPointApplicationRepository;
        }

        public GetPointApplicationResultRp RetrievePointApplicationBy(long pRowID, long pUserID) {
            return _pointApplicationRepository.RetrievePointApplicationBy(pRowID, pUserID);
        }

        public GetAgentLatestPointApplicationResultRp RetrieveAgentLatestPointApplicationBy(string pAgentCodeIn) {
            return _pointApplicationRepository.RetrieveAgentLatestPointApplicationBy(pAgentCodeIn);
        }

        public SetAgentApplicationRp CreatePointApplication(long pExecutedBy, string pAgentCodeIn, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return CreateAgentApplication(Share.Global.Constants.AgentApplication.RecType.POINT_APP, pExecutedBy, pAgentCodeIn, Share.Global.Constants.AgentApplication.SubRecType.POINT_APP, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp ExaminePointApplication(long? rowID, long pExecutedBy, char? pRecStatus, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return ExamineAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.POINT_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp CancelPointApplication(long? rowID, long pExecutedBy) {
            return CancelAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.POINT_APP, pExecutedBy);
        }

        public SetAgentApplicationRp ResubmitPointApplication(long? rowID, long pExecutedBy, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason) {
            return ResubmitAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.POINT_APP, pExecutedBy, pAppliedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }

        public SetAgentApplicationRp SetPointApplication(long? rowID, long pExecutedBy, char? pRecStatus, PointApplicationDtlDomainRt[] pDtl, string pAppliedReason, string pExaminedReason) {
            return SetAgentApplication(rowID, Share.Global.Constants.AgentApplication.RecType.POINT_APP, pExecutedBy, pRecStatus, pAppliedReason, pExaminedReason, null, pDtl == null ? null : JsonConvert.SerializeObject(pDtl));
        }
    }
}